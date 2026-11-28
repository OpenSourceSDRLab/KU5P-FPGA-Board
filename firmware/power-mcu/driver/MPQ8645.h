


unsigned char  Single_Write(unsigned char REG_Address,unsigned char REG_data);
unsigned char  Single_Read(unsigned char REG_Address);
unsigned short Word_Read(unsigned char REG_Address);
void  Init_MPQ8645(int mode);
unsigned char read_chip_state();
int get_pg_state();
void mpq8645_pin_init();
void mpq8645_ctrl_en();
#define	MPQ8645_Addr   0x60


#define ADDR_OPERATION 0X01
#define ON_OFF_CONFIG 0X02
#define CLEAR_FAULTS 0X03
#define WRITE_PROTECT 0X10
#define STORE_USER_ALL 0X15
#define RESTORE_USER_ALL 0X16
#define CAPABILITY 0X19
#define VOUT_MODE 0X20

#define VOUT_COMMAND 0X21
#define VOUT_MAX		0X24
#define VOUT_MARGIN_HIGH		0X25
#define VOUT_MARGIN_LOW		0X26
#define VOUT_MAX		0X24
#define VOUT_SCALE_LOOP	0X29
#define VOUT_MIN			0X2b
#define VIN_ON				0X35
#define VIN_OFF				0X36
#define MFR_CTRL_VOUT 0xD1
#define READ_VOUT 0x8B

#define STATUS_WORD 0X79
#define STATUS_VOUT 0x7A
#define STATUS_IOUT 0x7B
#define READ_IOUT 0X8C
#define IOUT_OC_FAULT_LIMIT 0X46
#define IOUT_OC_WARN_LIMIT  0X4A
#define VIN_UV_WARN_LIMIT 0x58
#define READ_VIN 0X88

















