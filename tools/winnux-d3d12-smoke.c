/* Submit a Direct3D 12 buffer copy and verify the bytes returned by the device. */
#define COBJMACROS
#include <windows.h>
#include <d3d12.h>
#include <dxgi1_2.h>
#include <stdio.h>
#include <string.h>

static HRESULT create_buffer(ID3D12Device *device, D3D12_HEAP_TYPE type,
    D3D12_RESOURCE_STATES state, UINT64 size, ID3D12Resource **buffer)
{
    D3D12_HEAP_PROPERTIES heap = {0};
    D3D12_RESOURCE_DESC desc = {0};
    heap.Type = type;
    heap.CreationNodeMask = 1;
    heap.VisibleNodeMask = 1;
    desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
    desc.Width = size;
    desc.Height = 1;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.SampleDesc.Count = 1;
    desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
    return ID3D12Device_CreateCommittedResource(device, &heap, D3D12_HEAP_FLAG_NONE,
        &desc, state, NULL, &IID_ID3D12Resource, (void **)buffer);
}

#define CHECK(call) do { \
    HRESULT status = (call); \
    if (FAILED(status)) { \
        fprintf(stderr, "%s failed: 0x%08lx\n", #call, (unsigned long)status); \
        goto cleanup; \
    } \
} while (0)

int main(void)
{
    static const unsigned char payload[] = {0x57, 0x69, 0x6e, 0x6e, 0x75, 0x78, 0x12, 0xa5};
    IDXGIFactory1 *factory = NULL;
    IDXGIAdapter1 *adapter = NULL;
    ID3D12Device *device = NULL;
    ID3D12CommandQueue *queue = NULL;
    ID3D12CommandAllocator *allocator = NULL;
    ID3D12GraphicsCommandList *commands = NULL;
    ID3D12Fence *fence = NULL;
    ID3D12Resource *upload = NULL, *readback = NULL;
    HANDLE event = NULL;
    DXGI_ADAPTER_DESC1 desc;
    D3D12_COMMAND_QUEUE_DESC queue_desc = {0};
    D3D12_RANGE empty = {0, 0}, bytes = {0, sizeof(payload)};
    void *mapped;
    int result = 1;

    CHECK(CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&factory));
    CHECK(IDXGIFactory1_EnumAdapters1(factory, 0, &adapter));
    CHECK(IDXGIAdapter1_GetDesc1(adapter, &desc));
    printf("Adapter: %04x:%04x | Software: %s\n", desc.VendorId, desc.DeviceId,
        (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE) ? "yes" : "no");
    CHECK(D3D12CreateDevice((IUnknown *)adapter, D3D_FEATURE_LEVEL_11_0,
        &IID_ID3D12Device, (void **)&device));

    queue_desc.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
    CHECK(ID3D12Device_CreateCommandQueue(device, &queue_desc, &IID_ID3D12CommandQueue, (void **)&queue));
    CHECK(ID3D12Device_CreateCommandAllocator(device, queue_desc.Type,
        &IID_ID3D12CommandAllocator, (void **)&allocator));
    CHECK(ID3D12Device_CreateCommandList(device, 0, queue_desc.Type, allocator, NULL,
        &IID_ID3D12GraphicsCommandList, (void **)&commands));
    CHECK(ID3D12Device_CreateFence(device, 0, D3D12_FENCE_FLAG_NONE, &IID_ID3D12Fence, (void **)&fence));
    CHECK(create_buffer(device, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_STATE_GENERIC_READ,
        sizeof(payload), &upload));
    CHECK(create_buffer(device, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_STATE_COPY_DEST,
        sizeof(payload), &readback));

    event = CreateEventA(NULL, FALSE, FALSE, NULL);
    if (!event) {
        fprintf(stderr, "CreateEvent failed: %lu\n", (unsigned long)GetLastError());
        goto cleanup;
    }

    CHECK(ID3D12Resource_Map(upload, 0, &empty, &mapped));
    memcpy(mapped, payload, sizeof(payload));
    ID3D12Resource_Unmap(upload, 0, &bytes);
    ID3D12GraphicsCommandList_CopyBufferRegion(commands, readback, 0, upload, 0, sizeof(payload));
    CHECK(ID3D12GraphicsCommandList_Close(commands));
    ID3D12CommandList *lists[] = {(ID3D12CommandList *)commands};
    ID3D12CommandQueue_ExecuteCommandLists(queue, 1, lists);
    CHECK(ID3D12CommandQueue_Signal(queue, fence, 1));
    CHECK(ID3D12Fence_SetEventOnCompletion(fence, 1, event));
    if (WaitForSingleObject(event, 10000) != WAIT_OBJECT_0) {
        fprintf(stderr, "Direct3D 12 copy did not complete.\n");
        goto cleanup;
    }
    CHECK(ID3D12Device_GetDeviceRemovedReason(device));
    CHECK(ID3D12Resource_Map(readback, 0, &bytes, &mapped));
    result = memcmp(mapped, payload, sizeof(payload)) != 0;
    ID3D12Resource_Unmap(readback, 0, &empty);
    printf("Direct3D 12 buffer copy: %zu bytes | %s\n", sizeof(payload), result ? "FAIL" : "PASS");

cleanup:
    if (event) CloseHandle(event);
    if (fence) ID3D12Fence_Release(fence);
    if (commands) ID3D12GraphicsCommandList_Release(commands);
    if (allocator) ID3D12CommandAllocator_Release(allocator);
    if (queue) ID3D12CommandQueue_Release(queue);
    if (readback) ID3D12Resource_Release(readback);
    if (upload) ID3D12Resource_Release(upload);
    if (device) ID3D12Device_Release(device);
    if (adapter) IDXGIAdapter1_Release(adapter);
    if (factory) IDXGIFactory1_Release(factory);
    return result;
}
