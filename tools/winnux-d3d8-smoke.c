#define COBJMACROS
#include <windows.h>
#include <d3d8.h>
#include <stdio.h>

int main(void)
{
    HWND window = CreateWindowA("STATIC", "Winnux Direct3D 8",
        WS_OVERLAPPEDWINDOW | WS_VISIBLE, CW_USEDEFAULT, CW_USEDEFAULT,
        360, 260, NULL, NULL, GetModuleHandleA(NULL), NULL);
    IDirect3D8 *api = Direct3DCreate8(D3D_SDK_VERSION);
    if (!window || !api)
        return 1;

    D3DPRESENT_PARAMETERS settings = {0};
    settings.Windowed = TRUE;
    settings.hDeviceWindow = window;
    settings.SwapEffect = D3DSWAPEFFECT_DISCARD;
    settings.BackBufferWidth = 320;
    settings.BackBufferHeight = 200;
    settings.BackBufferFormat = D3DFMT_X8R8G8B8;
    settings.Flags = D3DPRESENTFLAG_LOCKABLE_BACKBUFFER;

    IDirect3DDevice8 *device = NULL;
    HRESULT status = IDirect3D8_CreateDevice(api, D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL,
        window, D3DCREATE_SOFTWARE_VERTEXPROCESSING, &settings, &device);
    if (FAILED(status)) {
        fprintf(stderr, "CreateDevice failed: 0x%08lx\n", (unsigned long)status);
        return 2;
    }

    const DWORD expected = 0x112233;
    if (FAILED(IDirect3DDevice8_Clear(device, 0, NULL, D3DCLEAR_TARGET, expected, 1.0, 0)))
        return 3;

    IDirect3DSurface8 *surface = NULL;
    if (FAILED(IDirect3DDevice8_GetBackBuffer(device, 0, D3DBACKBUFFER_TYPE_MONO, &surface)))
        return 4;
    D3DLOCKED_RECT pixels;
    if (FAILED(IDirect3DSurface8_LockRect(surface, &pixels, NULL, D3DLOCK_READONLY)))
        return 5;
    DWORD actual = *(const DWORD *)pixels.pBits & 0xffffff;
    IDirect3DSurface8_UnlockRect(surface);
    IDirect3DSurface8_Release(surface);

    if (actual != expected) {
        fprintf(stderr, "Unexpected pixel: %06lx\n", (unsigned long)actual);
        return 6;
    }
    if (FAILED(IDirect3DDevice8_Present(device, NULL, NULL, NULL, NULL)))
        return 7;
    printf("Direct3D 8 pixel RGB: %06lx | PASS\n", (unsigned long)actual);
    IDirect3DDevice8_Release(device);
    IDirect3D8_Release(api);
    DestroyWindow(window);
    return 0;
}
