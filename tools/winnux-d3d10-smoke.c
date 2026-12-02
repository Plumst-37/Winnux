/* Build with -DTEST_D3D10_1 to exercise the Direct3D 10.1 entry point. */
#define COBJMACROS
#include <windows.h>
#include <d3d10_1.h>
#include <stdio.h>

#define CHECK(call) do { \
    HRESULT status = (call); \
    if (FAILED(status)) { \
        fprintf(stderr, "%s failed: 0x%08lx\n", #call, (unsigned long)status); \
        goto cleanup; \
    } \
} while (0)

int main(void)
{
    HWND window = CreateWindowA("STATIC", "Winnux Direct3D 10",
        WS_OVERLAPPEDWINDOW | WS_VISIBLE, CW_USEDEFAULT, CW_USEDEFAULT,
        360, 260, NULL, NULL, GetModuleHandleA(NULL), NULL);
    if (!window)
        return 1;

    const FLOAT color[4] = {0.0f, 1.0f, 0.0f, 1.0f};
    const unsigned char expected[4] = {0, 255, 0, 255};
    IDXGISwapChain *swap = NULL;
    ID3D10Device *device = NULL;
    ID3D10Texture2D *back_buffer = NULL, *readback = NULL;
    ID3D10RenderTargetView *target = NULL;
    D3D10_MAPPED_TEXTURE2D data;
    D3D10_TEXTURE2D_DESC texture;
    DXGI_SWAP_CHAIN_DESC desc = {0};
    HMODULE frontend = NULL;
    int result = 1;
    desc.BufferDesc.Width = 320;
    desc.BufferDesc.Height = 200;
    desc.BufferDesc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    desc.SampleDesc.Count = 1;
    desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    desc.BufferCount = 1;
    desc.OutputWindow = window;
    desc.Windowed = TRUE;
    desc.SwapEffect = DXGI_SWAP_EFFECT_DISCARD;

#ifdef TEST_D3D10_1
    typedef HRESULT (WINAPI *CreateDevice1)(IDXGIAdapter *, D3D10_DRIVER_TYPE,
        HMODULE, UINT, D3D10_FEATURE_LEVEL1, UINT, DXGI_SWAP_CHAIN_DESC *,
        IDXGISwapChain **, ID3D10Device1 **);
    ID3D10Device1 *device1 = NULL;
    frontend = LoadLibraryA("d3d10_1.dll");
    CreateDevice1 create_device = frontend ?
        (CreateDevice1)(void *)GetProcAddress(frontend, "D3D10CreateDeviceAndSwapChain1") : NULL;
    if (!create_device) {
        fprintf(stderr, "Cannot load the Direct3D 10.1 entry point.\n");
        goto cleanup;
    }
    CHECK(create_device(NULL, D3D10_DRIVER_TYPE_HARDWARE, NULL, 0,
        D3D10_FEATURE_LEVEL_10_1, D3D10_1_SDK_VERSION, &desc, &swap, &device1));
    device = (ID3D10Device *)device1;
    const char *api = "Direct3D 10.1";
#else
    CHECK(D3D10CreateDeviceAndSwapChain(NULL, D3D10_DRIVER_TYPE_HARDWARE, NULL, 0,
        D3D10_SDK_VERSION, &desc, &swap, &device));
    const char *api = "Direct3D 10";
#endif

    CHECK(IDXGISwapChain_GetBuffer(swap, 0, &IID_ID3D10Texture2D, (void **)&back_buffer));
    CHECK(ID3D10Device_CreateRenderTargetView(device, (ID3D10Resource *)back_buffer, NULL, &target));
    ID3D10Device_ClearRenderTargetView(device, target, color);

    ID3D10Texture2D_GetDesc(back_buffer, &texture);
    texture.Usage = D3D10_USAGE_STAGING;
    texture.BindFlags = 0;
    texture.CPUAccessFlags = D3D10_CPU_ACCESS_READ;
    texture.MiscFlags = 0;
    CHECK(ID3D10Device_CreateTexture2D(device, &texture, NULL, &readback));
    ID3D10Device_CopyResource(device, (ID3D10Resource *)readback, (ID3D10Resource *)back_buffer);
    CHECK(ID3D10Texture2D_Map(readback, 0, D3D10_MAP_READ, 0, &data));
    const unsigned char *pixel = data.pData;
    int matches = pixel[0] == expected[0] && pixel[1] == expected[1] &&
        pixel[2] == expected[2] && pixel[3] == expected[3];
    printf("%s pixel RGBA: %u,%u,%u,%u | %s\n", api, pixel[0], pixel[1], pixel[2], pixel[3],
        matches ? "PASS" : "FAIL");
    ID3D10Texture2D_Unmap(readback, 0);
    if (!matches)
        goto cleanup;

    CHECK(IDXGISwapChain_Present(swap, 0, 0));
    puts("Present: PASS");
    result = 0;

cleanup:
    if (readback) ID3D10Texture2D_Release(readback);
    if (target) ID3D10RenderTargetView_Release(target);
    if (back_buffer) ID3D10Texture2D_Release(back_buffer);
    if (swap) IDXGISwapChain_Release(swap);
    if (device) ID3D10Device_Release(device);
    if (frontend) FreeLibrary(frontend);
    DestroyWindow(window);
    return result;
}
