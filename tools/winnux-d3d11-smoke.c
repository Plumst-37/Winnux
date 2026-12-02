/* Direct3D 11 device, shaders and presentation smoke test for Windows or Wine. */
#define COBJMACROS
#include <windows.h>
#include <d3d11.h>
#include <d3dcompiler.h>
#include <dxgi.h>
#include <stdio.h>
#include <stdlib.h>

#ifndef WINNUX_TEST_SECONDS
#define WINNUX_TEST_SECONDS 8
#endif

enum { WIDTH = 1280, HEIGHT = 720, CAPACITY = 262144 };
static double frame_times[CAPACITY];

static int compare_double(const void *a, const void *b)
{
    const double left = *(const double *)a;
    const double right = *(const double *)b;
    return (left > right) - (left < right);
}

static void print_adapter(ID3D11Device *device)
{
    IDXGIDevice *dxgi_device = NULL;
    IDXGIAdapter *adapter = NULL;
    DXGI_ADAPTER_DESC description;
    char name[512];
    if (FAILED(ID3D11Device_QueryInterface(device, &IID_IDXGIDevice, (void **)&dxgi_device)))
        return;
    if (SUCCEEDED(IDXGIDevice_GetAdapter(dxgi_device, &adapter))) {
        if (SUCCEEDED(IDXGIAdapter_GetDesc(adapter, &description)) &&
            WideCharToMultiByte(CP_UTF8, 0, description.Description, -1, name, sizeof(name), NULL, NULL))
            printf("Adapter: %s (%04lx:%04lx)\n", name,
                   (unsigned long)description.VendorId, (unsigned long)description.DeviceId);
        IDXGIAdapter_Release(adapter);
    }
    IDXGIDevice_Release(dxgi_device);
}

static HRESULT compile_shader(const char *profile, ID3DBlob **bytecode)
{
    static const char source[] =
        "float4 vs(uint id : SV_VertexID) : SV_Position {"
        "  float2 p = id == 0 ? float2(-0.8, -0.8) :"
        "             id == 1 ? float2(0, 0.8) : float2(0.8, -0.8);"
        "  return float4(p, 0, 1);"
        "}"
        "float4 ps() : SV_Target { return float4(1, 0.25, 0.5, 1); }";
    ID3DBlob *errors = NULL;
    const char *entry = profile[0] == 'v' ? "vs" : "ps";
    HRESULT status = D3DCompile(source, sizeof(source) - 1, "winnux-smoke.hlsl",
        NULL, NULL, entry, profile, 0, 0, bytecode, &errors);
    if (errors) {
        fprintf(stderr, "%s compiler: %.*s\n", profile, (int)ID3D10Blob_GetBufferSize(errors),
            (const char *)ID3D10Blob_GetBufferPointer(errors));
        ID3D10Blob_Release(errors);
    }
    return status;
}

static HRESULT setup_triangle(ID3D11Device *device, ID3D11DeviceContext *context,
    ID3D11RenderTargetView *target)
{
    ID3DBlob *vs_code = NULL, *ps_code = NULL;
    ID3D11VertexShader *vertex_shader = NULL;
    ID3D11PixelShader *pixel_shader = NULL;
    HRESULT status = compile_shader("vs_5_0", &vs_code);
    if (FAILED(status))
        goto done;
    status = compile_shader("ps_5_0", &ps_code);
    if (FAILED(status))
        goto done;
    status = ID3D11Device_CreateVertexShader(device, ID3D10Blob_GetBufferPointer(vs_code),
        ID3D10Blob_GetBufferSize(vs_code), NULL, &vertex_shader);
    if (FAILED(status))
        goto done;
    status = ID3D11Device_CreatePixelShader(device, ID3D10Blob_GetBufferPointer(ps_code),
        ID3D10Blob_GetBufferSize(ps_code), NULL, &pixel_shader);
    if (FAILED(status))
        goto done;

    const D3D11_VIEWPORT viewport = {0, 0, WIDTH, HEIGHT, 0, 1};
    ID3D11DeviceContext_RSSetViewports(context, 1, &viewport);
    ID3D11DeviceContext_OMSetRenderTargets(context, 1, &target, NULL);
    ID3D11DeviceContext_IASetPrimitiveTopology(context, D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
    ID3D11DeviceContext_VSSetShader(context, vertex_shader, NULL, 0);
    ID3D11DeviceContext_PSSetShader(context, pixel_shader, NULL, 0);

done:
    if (pixel_shader) ID3D11PixelShader_Release(pixel_shader);
    if (vertex_shader) ID3D11VertexShader_Release(vertex_shader);
    if (ps_code) ID3D10Blob_Release(ps_code);
    if (vs_code) ID3D10Blob_Release(vs_code);
    return status;
}

static int verify_triangle(ID3D11Device *device, ID3D11DeviceContext *context,
    ID3D11Texture2D *buffer, ID3D11RenderTargetView *target)
{
    D3D11_TEXTURE2D_DESC description = {0};
    description.Width = description.Height = description.MipLevels = description.ArraySize = 1;
    description.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    description.SampleDesc.Count = 1;
    description.Usage = D3D11_USAGE_STAGING;
    description.CPUAccessFlags = D3D11_CPU_ACCESS_READ;
    ID3D11Texture2D *pixel = NULL;
    HRESULT status = ID3D11Device_CreateTexture2D(device, &description, NULL, &pixel);
    if (FAILED(status)) {
        fprintf(stderr, "Readback texture failed: 0x%08lx\n", (unsigned long)status);
        return 0;
    }

    const FLOAT background[4] = {0, 0, 0, 1};
    ID3D11DeviceContext_ClearRenderTargetView(context, target, background);
    ID3D11DeviceContext_Draw(context, 3, 0);
    const D3D11_BOX center = {WIDTH / 2, HEIGHT / 2, 0, WIDTH / 2 + 1, HEIGHT / 2 + 1, 1};
    ID3D11DeviceContext_CopySubresourceRegion(context, (ID3D11Resource *)pixel, 0, 0, 0, 0,
        (ID3D11Resource *)buffer, 0, &center);
    D3D11_MAPPED_SUBRESOURCE mapped;
    status = ID3D11DeviceContext_Map(context, (ID3D11Resource *)pixel, 0, D3D11_MAP_READ, 0, &mapped);
    int verified = 0;
    if (SUCCEEDED(status)) {
        const unsigned char *rgba = mapped.pData;
        verified = rgba[0] == 255 && abs(rgba[1] - 64) <= 1 && abs(rgba[2] - 128) <= 1 && rgba[3] == 255;
        printf("Shader pixel RGBA: %u,%u,%u,%u | %s\n", rgba[0], rgba[1], rgba[2], rgba[3],
            verified ? "PASS" : "FAIL");
        ID3D11DeviceContext_Unmap(context, (ID3D11Resource *)pixel, 0);
    } else {
        fprintf(stderr, "Pixel readback failed: 0x%08lx\n", (unsigned long)status);
    }
    ID3D11Texture2D_Release(pixel);
    return verified;
}

int main(void)
{
    HINSTANCE instance = GetModuleHandleW(NULL);
    WNDCLASSW window_class = {0};
    window_class.lpfnWndProc = DefWindowProcW;
    window_class.hInstance = instance;
    window_class.lpszClassName = L"WinnuxD3D11Smoke";
    if (!RegisterClassW(&window_class))
        return 1;

    RECT bounds = {0, 0, WIDTH, HEIGHT};
    AdjustWindowRect(&bounds, WS_OVERLAPPEDWINDOW, FALSE);
    HWND window = CreateWindowW(window_class.lpszClassName, L"Winnux Direct3D 11 Smoke",
        WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, bounds.right - bounds.left,
        bounds.bottom - bounds.top, NULL, NULL, instance, NULL);
    if (!window)
        return 1;

    DXGI_SWAP_CHAIN_DESC swap = {0};
    swap.BufferDesc.Width = WIDTH;
    swap.BufferDesc.Height = HEIGHT;
    swap.BufferDesc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    swap.SampleDesc.Count = 1;
    swap.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    swap.BufferCount = 2;
    swap.OutputWindow = window;
    swap.Windowed = TRUE;
    swap.SwapEffect = DXGI_SWAP_EFFECT_DISCARD;
    const D3D_FEATURE_LEVEL requested = D3D_FEATURE_LEVEL_11_0;
    D3D_FEATURE_LEVEL level;
    IDXGISwapChain *chain = NULL;
    ID3D11Device *device = NULL;
    ID3D11DeviceContext *context = NULL;
    ID3D11Texture2D *buffer = NULL;
    ID3D11RenderTargetView *target = NULL;
    int result = 1;
    HRESULT status = D3D11CreateDeviceAndSwapChain(NULL, D3D_DRIVER_TYPE_HARDWARE, NULL, 0,
        &requested, 1, D3D11_SDK_VERSION, &swap, &chain, &device, &level, &context);
    if (FAILED(status)) {
        fprintf(stderr, "D3D11CreateDeviceAndSwapChain failed: 0x%08lx\n", (unsigned long)status);
        goto cleanup;
    }

    print_adapter(device);
    status = IDXGISwapChain_GetBuffer(chain, 0, &IID_ID3D11Texture2D, (void **)&buffer);
    if (FAILED(status))
        goto buffer_error;
    status = ID3D11Device_CreateRenderTargetView(device, (ID3D11Resource *)buffer, NULL, &target);
    if (FAILED(status))
        goto buffer_error;

    status = setup_triangle(device, context, target);
    if (FAILED(status)) {
        fprintf(stderr, "Shader setup failed: 0x%08lx\n", (unsigned long)status);
        goto cleanup;
    }
    if (!verify_triangle(device, context, buffer, target))
        goto cleanup;

    printf("Feature level: 0x%x | Swap chain: %ux%u\n", (unsigned)level, WIDTH, HEIGHT);
    ShowWindow(window, SW_SHOW);
    LARGE_INTEGER frequency, start, now;
    QueryPerformanceFrequency(&frequency);
    QueryPerformanceCounter(&start);
    now = start;
    double elapsed = 0;
    size_t frames = 0;
    while (frames < CAPACITY && elapsed < WINNUX_TEST_SECONDS) {
        MSG message;
        while (PeekMessageW(&message, NULL, 0, 0, PM_REMOVE)) {
            if (message.message == WM_QUIT || message.message == WM_CLOSE)
                goto cleanup;
            TranslateMessage(&message);
            DispatchMessageW(&message);
        }
        const float phase = (float)(frames % 256) / 255.0f;
        const FLOAT color[4] = {phase, 0.18f, 1.0f - phase, 1.0f};
        ID3D11DeviceContext_ClearRenderTargetView(context, target, color);
        ID3D11DeviceContext_Draw(context, 3, 0);
        status = IDXGISwapChain_Present(chain, 0, 0);
        if (status != S_OK) {
            fprintf(stderr, "Present stopped: 0x%08lx\n", (unsigned long)status);
            goto cleanup;
        }
        const LONGLONG previous = now.QuadPart;
        QueryPerformanceCounter(&now);
        frame_times[frames++] = 1000.0 * (now.QuadPart - previous) / frequency.QuadPart;
        elapsed = (double)(now.QuadPart - start.QuadPart) / frequency.QuadPart;
    }
    qsort(frame_times, frames, sizeof(*frame_times), compare_double);
    printf("Frames: %zu | FPS: %.1f | p95: %.2f ms | p99: %.2f ms | max: %.2f ms\n",
           frames, frames / elapsed, frame_times[(frames * 95 + 99) / 100 - 1],
           frame_times[(frames * 99 + 99) / 100 - 1], frame_times[frames - 1]);
    result = 0;
    goto cleanup;

buffer_error:
    fprintf(stderr, "Back buffer setup failed: 0x%08lx\n", (unsigned long)status);
cleanup:
    if (target) ID3D11RenderTargetView_Release(target);
    if (buffer) ID3D11Texture2D_Release(buffer);
    if (context) ID3D11DeviceContext_Release(context);
    if (chain) IDXGISwapChain_Release(chain);
    if (device) ID3D11Device_Release(device);
    DestroyWindow(window);
    return result;
}
