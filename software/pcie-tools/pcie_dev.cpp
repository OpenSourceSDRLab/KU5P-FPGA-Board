#ifdef __cplusplus
extern "C" {
#endif

#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
#include <strsafe.h>
#include <stdint.h>
#include <tchar.h>
#include <Windows.h>
#include <SetupAPI.h>
#include <INITGUID.H>
#include <WinIoCtl.h>
#include "xdma_public.h"

#pragma comment(lib, "setupapi.lib")

#define ONE_MB (1024UL * 1024UL)

/* helper struct to remember the Xdma device names */
typedef struct {
    TCHAR base_path[MAX_PATH + 1];  /* path to first found Xdma device */
    TCHAR c2h0_path[MAX_PATH + 1];	/* card to host DMA 0 */
    TCHAR h2c0_path[MAX_PATH + 1];	/* host to card DMA 0 */
    PBYTE buffer_c2h;   /* pointer to the allocated buffer card to host*/
    PBYTE buffer_h2c;   /* pointer to the allocated buffer host to card*/
    DWORD buf_c2h_size; /* size of the buffer c2h in bytes */
    DWORD buf_h2c_size; /* size of the buffer h2c in bytes */
    HANDLE c2h0;
    HANDLE h2c0;
} xdma_device;

xdma_device xdma;

typedef struct {
    LARGE_INTEGER start;
    LARGE_INTEGER end;
    LARGE_INTEGER freq;
} Timer;

__inline static void timer_start(Timer *timer) {
    QueryPerformanceFrequency(&timer->freq);
    QueryPerformanceCounter(&timer->start);
}

__inline static double timer_elapsed_sec(Timer *timer) {
    QueryPerformanceCounter(&timer->end);
    return ((timer->end.QuadPart - timer->start.QuadPart) / (double)timer->freq.QuadPart);
}

//Find the XDMA device
static DWORD find_devices(GUID guid, PTCHAR devpath, size_t len_devpath)
{

    HDEVINFO device_info = SetupDiGetClassDevs((LPGUID)&guid, NULL, NULL, DIGCF_PRESENT | DIGCF_DEVICEINTERFACE);
    if (device_info == INVALID_HANDLE_VALUE) {
        fprintf(stderr, "GetDevices INVALID_HANDLE_VALUE\n");
        exit(-1);
    }

    SP_DEVICE_INTERFACE_DATA device_interface;
    device_interface.cbSize = sizeof(SP_DEVICE_INTERFACE_DATA);

    // enumerate through devices
    DWORD index;
    for (index = 0; SetupDiEnumDeviceInterfaces(device_info, NULL, &guid, index, &device_interface); ++index) {

        // get required buffer size
        ULONG detailLength = 0;
        if (!SetupDiGetDeviceInterfaceDetail(device_info, &device_interface, NULL, 0, &detailLength, NULL) && GetLastError() != ERROR_INSUFFICIENT_BUFFER) {
            fprintf(stderr, "SetupDiGetDeviceInterfaceDetail - get length failed\n");
            break;
        }

        // allocate space for device interface detail
        PSP_DEVICE_INTERFACE_DETAIL_DATA dev_detail = (PSP_DEVICE_INTERFACE_DETAIL_DATA)HeapAlloc(GetProcessHeap(), HEAP_ZERO_MEMORY, detailLength);
        if (!dev_detail) {
            fprintf(stderr, "HeapAlloc failed\n");
            break;
        }
        dev_detail->cbSize = sizeof(SP_DEVICE_INTERFACE_DETAIL_DATA);

        // get device interface detail
        if (!SetupDiGetDeviceInterfaceDetail(device_info, &device_interface, dev_detail, detailLength, NULL, NULL)) {
            fprintf(stderr, "SetupDiGetDeviceInterfaceDetail - get detail failed\n");
            HeapFree(GetProcessHeap(), 0, dev_detail);
            break;
        }

        StringCchCopy(devpath, len_devpath, dev_detail->DevicePath);
        HeapFree(GetProcessHeap(), 0, dev_detail);
    }

    SetupDiDestroyDeviceInfoList(device_info);

    return index;
}

//Initialise PCIe
int pcie_init()
{
    int status = 1;

    // get device path from GUID
    DWORD num_devices = find_devices(GUID_DEVINTERFACE_XDMA, &xdma.base_path[0], sizeof(xdma.base_path));
    printf("Found %lu Xdma device%s.\n", num_devices, num_devices == 1 ? "" : "s");
    if (num_devices < 1){
        return -1;
    }

    // extend device path to include target device node (xdma_c2h, xdma_h2c)
    //Use the TCHAR string functions
    _tcscpy_s(xdma.h2c0_path, sizeof xdma.h2c0_path, &xdma.base_path[0]);
    _tcscat_s(xdma.h2c0_path, sizeof xdma.h2c0_path, L"\\h2c_0");
    _tcscpy_s(xdma.c2h0_path, sizeof xdma.c2h0_path, &xdma.base_path[0]);
    _tcscat_s(xdma.c2h0_path, sizeof xdma.c2h0_path, L"\\c2h_0");

    /* allocate buffer */
    xdma.buf_h2c_size = 8 * ONE_MB; // buffer host to card size
    xdma.buffer_h2c = (PBYTE)_aligned_malloc(xdma.buf_h2c_size, 4096);
    xdma.buf_c2h_size = 8 * ONE_MB; // buffer card to host size
    xdma.buffer_c2h = (PBYTE)_aligned_malloc(xdma.buf_c2h_size, 1024); //512 | 1024
    if (!xdma.buffer_c2h || !xdma.buffer_h2c) {
        status = -1;
        if(xdma.buffer_c2h)
            _aligned_free(xdma.buffer_c2h);
        else
            _aligned_free(xdma.buffer_h2c);
        fprintf(stderr, "Error allocate buffer , error code: %lu@\n", GetLastError());
    }

    return status;
}

//Open PCIe
int pcie_open()
{
    int status = 1;

    /* open XDMA Host-to-Card 0 device */
    xdma.h2c0 = CreateFile(xdma.h2c0_path, GENERIC_READ | GENERIC_WRITE,
                                        0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (xdma.h2c0 == INVALID_HANDLE_VALUE) {
        fprintf(stderr, "Error opening device, win32 error code: %lu\n", GetLastError());
        _tprintf(L"Error opening device, xdma.base_path: %s@\n",xdma.base_path);
        _tprintf(L"xdma.h2c0_path = %s\n",xdma.h2c0_path);
        status = -1;
        goto cleanup_handles;
    }

    /* open XDMA Card-to-Host 0 device */
    xdma.c2h0 = CreateFile(xdma.c2h0_path, GENERIC_READ | GENERIC_WRITE,
                                     0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (xdma.c2h0 == INVALID_HANDLE_VALUE) {
        fprintf(stderr, "Error opening device, win64 error code: %lu@\n", GetLastError());
        status = -1;
        goto cleanup_handles;
    }

    return status;

cleanup_handles:
    if (xdma.c2h0) CloseHandle(xdma.c2h0);
    if (xdma.h2c0) CloseHandle(xdma.h2c0);
    return status;
}

//Close PCIe
void pcie_close()
{
    CloseHandle(xdma.h2c0);
    CloseHandle(xdma.c2h0);

    _aligned_free(xdma.buffer_h2c);
    _aligned_free(xdma.buffer_c2h);
}

//write chanle
// test transfer data from Host PC to FPGA Card speed rate
unsigned int h2c_transfer_rate(DWORD size)
{
    Timer timer;
    double time_sec;
    double transfer_rate = 0;
    DWORD num_bytes_write = 0;
    DWORD total_write = 0;

    if (INVALID_SET_FILE_POINTER == SetFilePointer(xdma.h2c0, 0, NULL, FILE_BEGIN)) {
        fprintf(stderr, "Error setting file pointer, error code: %ld\n", GetLastError());
        return -1;
    }

    timer_start(&timer);

    while (total_write < size) {
        if (!WriteFile(xdma.h2c0, (LPVOID)xdma.buffer_h2c, xdma.buf_h2c_size, (LPDWORD)&num_bytes_write, NULL)) {
            fprintf(stderr, "WriteFile from device %ls failed: %ld\n", xdma.h2c0_path, GetLastError());
        }
        total_write += num_bytes_write;
    }

    time_sec = timer_elapsed_sec(&timer);
    transfer_rate = total_write/time_sec/ONE_MB;

    return (unsigned int)transfer_rate;
}

//read data chanel
//test transfer data from FPGA Card to Host PC speed rate
unsigned int c2h_transfer_rate(DWORD size)
{
    Timer timer;
    double time_sec;
    double transfer_rate = 0;
    DWORD num_bytes_read = 0;
    DWORD total_read = 0;

    if (INVALID_SET_FILE_POINTER == SetFilePointer(xdma.c2h0, 0, NULL, FILE_BEGIN)) {
        fprintf(stderr, "Error setting file pointer, error code: %ld\n", GetLastError());
        return -1;
    }

    timer_start(&timer);

    while (total_read < size) {
        if (!ReadFile(xdma.c2h0, (LPVOID)xdma.buffer_c2h, xdma.buf_c2h_size, (LPDWORD)&num_bytes_read, NULL)) {
            fprintf(stderr, "ReadFile from device %ls failed: %ld\n", xdma.c2h0_path, GetLastError());
        }
        total_read += num_bytes_read;
    }

    time_sec = timer_elapsed_sec(&timer);
    transfer_rate  = total_read/time_sec/ONE_MB;

    return (unsigned int)transfer_rate ;
}

//read ,xdma.c2h0
int read_pack(char *pData, int len, unsigned int offset)
{
    DWORD size;
    LARGE_INTEGER addr;

    memset(&addr, 0, sizeof(addr));
    addr.QuadPart = offset;

    if ((int)INVALID_SET_FILE_POINTER == SetFilePointerEx(xdma.c2h0, addr, NULL, FILE_BEGIN))
    {
        return 0;
    }
    if (!ReadFile(xdma.c2h0, pData, len, &size, NULL))
    {
        return 0;
    }
    return (int)size;
}

//write ,xdma.h2c0
int write_pack(char *pData, int len, unsigned int offset)
{
    DWORD size;
    LARGE_INTEGER addr;

    memset(&addr, 0, sizeof(addr));
    addr.QuadPart = offset;

    if ((int)INVALID_SET_FILE_POINTER == SetFilePointerEx(xdma.h2c0, addr, NULL, FILE_BEGIN))
    {
        return 0;
    }
    if (!WriteFile(xdma.h2c0, pData, len, &size, NULL))
    {
        return 0;
    }
    return (int)size;
}

int getHexFromText(char *pParseData, int parseLen, unsigned char *pBackData, int maxlen)
{
    int i;
    int cot=0;
    int sub=0;
    unsigned char d0;
    unsigned char d1;

    for(i=0;i<parseLen;i++)
    {
        if(pParseData[i] == ' ')
        {
            sub=0;
        }
        else
        {
            d1 = pParseData[i];
            if( (d1>='0') && (d1<='9') )
            {
                d1 -= '0';
            }
            else if( (d1>='a') && (d1<='f') )
            {
                d1 = d1-'a'+10;
            }
            else if( (d1>='A') && (d1<='F') )
            {
                d1 = d1-'A'+10;
            }
            else
            {
                continue;
            }
            if(sub)
            {
                d0 |= d1;
                pBackData[cot++] = d0;
                if(cot >= maxlen)
                {
                    break;
                }
                sub = 0;
            }
            else
            {
                sub = 1;
                d0 = d1<<4;
            }
        }
    }
    return cot;
}


#ifdef __cplusplus
}
#endif
