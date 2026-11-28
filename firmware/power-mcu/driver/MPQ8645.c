#include "stm32f0xx.h"
#include "MPQ8645.h"
#include "rtl.h"
#include "iic.h"


int get_pg_state()
{
	return GPIO_ReadInputDataBit(GPIOB,GPIO_Pin_8);
}

void mpq8645_ctrl_en()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_3);
}

void mpq8645_pin_init()
{
	GPIO_InitTypeDef        GPIO_InitStructure;
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOA, ENABLE);
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOB, ENABLE);
	//PG INPUT
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_0;  
	GPIO_InitStructure.GPIO_Mode =  GPIO_Mode_IN; 
	GPIO_InitStructure.GPIO_OType = GPIO_OType_OD;  
	GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_UP;
	GPIO_Init(GPIOA,&GPIO_InitStructure); 
	
	//CTRL PIN
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_3;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_OUT;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_PP;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_Init(GPIOB, &GPIO_InitStructure);
}


unsigned char Single_Write(unsigned char REG_Address,unsigned char REG_data)	
{
  	if(!IIC_I2C_Start())return FALSE;
    IIC_I2C_WriteByte(MPQ8645_Addr);  
    if(!IIC_I2C_WaitAck())
		{
			IIC_I2C_Stop(); 
			return FALSE;
		}
    IIC_I2C_WriteByte(REG_Address );  
    IIC_I2C_WaitAck();	
    IIC_I2C_WriteByte(REG_data);
    IIC_I2C_WaitAck();   
    IIC_I2C_Stop(); 
		IIC_I2C_delay();
    return TRUE;
}
unsigned char Word_Write(unsigned char REG_Address,unsigned short REG_data)	
{
		unsigned char data_l;
		unsigned char data_h;
		data_l=0xff&REG_data;
		data_h=0xff&(REG_data>>8);
  	if(!IIC_I2C_Start())return FALSE;
    IIC_I2C_WriteByte(MPQ8645_Addr);  
    if(!IIC_I2C_WaitAck())
		{
			IIC_I2C_Stop(); 
			return FALSE;
		}
    IIC_I2C_WriteByte(REG_Address );  
    IIC_I2C_WaitAck();	
    IIC_I2C_WriteByte(data_l);
    IIC_I2C_WaitAck();   
		IIC_I2C_WriteByte(data_h);
    IIC_I2C_WaitAck();  
    IIC_I2C_Stop(); 
		IIC_I2C_delay();
    return TRUE;
}

unsigned char Single_Read(unsigned char REG_Address)
{  
	unsigned char REG_data;
	if(!IIC_I2C_Start())return FALSE;
	IIC_I2C_WriteByte(MPQ8645_Addr); 
	if(!IIC_I2C_WaitAck())
	{
		IIC_I2C_Stop();
		return FALSE;
	}
	IIC_I2C_WriteByte(REG_Address);     
	IIC_I2C_WaitAck();
	IIC_I2C_Start();
	IIC_I2C_WriteByte(MPQ8645_Addr+1);
	IIC_I2C_WaitAck();

	REG_data= IIC_I2C_ReadByte();
	IIC_I2C_NoAck();
	IIC_I2C_Stop();
	return REG_data;
}		
		
unsigned short Word_Read(unsigned char REG_Address)
{
	unsigned char REG_data_L,REG_data_H;
	unsigned short REG_data;
	
	if(!IIC_I2C_Start())return FALSE;
	IIC_I2C_WriteByte(MPQ8645_Addr); 
	if(!IIC_I2C_WaitAck())
	{
		IIC_I2C_Stop();
		return FALSE;
	}
	IIC_I2C_WriteByte(REG_Address);     
	IIC_I2C_WaitAck();
	IIC_I2C_Start();
	IIC_I2C_WriteByte(MPQ8645_Addr+1);
	IIC_I2C_WaitAck();

	REG_data_L= IIC_I2C_ReadByte();
	IIC_I2C_Ack();
	REG_data_H= IIC_I2C_ReadByte();
	IIC_I2C_NoAck();
	IIC_I2C_Stop();
	REG_data=(unsigned short)((REG_data_H<<8)|REG_data_L);
	return REG_data;
}


 void  Init_MPQ8645(int mode)
{
	mpq8645_pin_init();
	if(mode==0)Word_Write(VOUT_COMMAND,0X1AF);
	else if(mode==1)Word_Write(VOUT_COMMAND,0X1B8);
	Word_Write(VIN_ON,0x0010);
	Word_Write(VIN_OFF,0x000F);
	Word_Write(VOUT_MIN,0x000A);
	Word_Write(VOUT_MARGIN_LOW,0x0100);
	Word_Write(VOUT_MARGIN_HIGH,0x200);
	Single_Write(MFR_CTRL_VOUT,0X41);
}

unsigned char  chip_operation;
unsigned char  chip_onoff_config;
unsigned short vout_commad=0;
unsigned short vout_max=0;
unsigned short vin_on;
unsigned short vout_sense=0;
unsigned short statu_word=0;
unsigned char  status_vout=0;
unsigned char  status_iout=0;
unsigned short iout_read=0;
unsigned short VIN=0;

unsigned char read_chip_state()
{
	chip_operation=Single_Read(ADDR_OPERATION);
	chip_onoff_config=Single_Read(ON_OFF_CONFIG);
	vout_commad=Word_Read(VOUT_COMMAND);
	vout_max=Word_Read(VOUT_MAX);
	
	vin_on=Word_Read(VIN_ON);
	vout_sense=Word_Read(READ_VOUT);
	iout_read=Word_Read(READ_IOUT);
	statu_word=Word_Read(STATUS_WORD);
	status_vout=Single_Read(STATUS_VOUT);
	status_iout=Single_Read(STATUS_IOUT);
	VIN=Word_Read(READ_VIN);
	return 1;
}


