#ifndef PCIE_DEV_H
#define PCIE_DEV_H

#ifdef __cplusplus
extern "C" {
#endif

int pcie_init();
int pcie_open();
void pcie_close();
unsigned int h2c_transfer_rate(unsigned long size);
unsigned int c2h_transfer_rate(unsigned long size);
int write_pack(char *pData, int len, unsigned int offset);
int read_pack(char *pData, int len, unsigned int offset);
int getHexFromText(char *pParseData, int parseLen, unsigned char *pBackData, int maxlen);
#ifdef __cplusplus
}
#endif

#endif // PCIE_DEV_H
