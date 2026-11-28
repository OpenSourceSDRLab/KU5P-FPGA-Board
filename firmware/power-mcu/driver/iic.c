#include "iic.h"
#include "stm32f0xx.h"

void IIC_Io_Config(void)
{
  GPIO_InitTypeDef GPIO_InitStructure;
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOA, ENABLE);
  RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOB, ENABLE);
	//SCL
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_8;  
	GPIO_InitStructure.GPIO_Mode =  GPIO_Mode_OUT; 
	GPIO_InitStructure.GPIO_OType = GPIO_OType_PP;  
	GPIO_Init(GPIOB,&GPIO_InitStructure);  
	
	//SDA
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_1;    
	GPIO_InitStructure.GPIO_OType =   GPIO_OType_OD;  
	GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_UP;
	GPIO_Init(GPIOA,&GPIO_InitStructure);  
}


void IIC_I2C_delay(void)
{	
   int i=300; 
   while(i) 
   { 
     i--; 
   }  
}

u8 IIC_I2C_Start(void)
{
	IIC_SDA_H;
	IIC_SCL_H;
	IIC_I2C_delay();
	if(!IIC_SDA_read)return FALSE;
	IIC_SDA_L;
	IIC_I2C_delay();
	if(IIC_SDA_read) return FALSE;
	IIC_SDA_L;
	IIC_I2C_delay();
	return TRUE;
}

void IIC_I2C_Stop(void)
{
	IIC_SCL_L;
	IIC_I2C_delay();
	IIC_SDA_L;
	IIC_I2C_delay();
	IIC_SCL_H;
	IIC_I2C_delay();
	IIC_SDA_H;
	IIC_I2C_delay();
} 

void IIC_I2C_Ack(void)
{	
	IIC_SCL_L;
	IIC_I2C_delay();
	IIC_SDA_L;
	IIC_I2C_delay();
	IIC_SCL_H;
	IIC_I2C_delay();
	IIC_SCL_L;
	IIC_I2C_delay();
}   

void IIC_I2C_NoAck(void)
{	
	IIC_SCL_L;
	IIC_I2C_delay();
	IIC_SDA_H;
	IIC_I2C_delay();
	IIC_SCL_H;
	IIC_I2C_delay();
	IIC_SCL_L;
	IIC_I2C_delay();
} 

u8 IIC_I2C_WaitAck(void) 
{
	IIC_SCL_L;
	IIC_I2C_delay();
	IIC_SDA_H;			
	IIC_I2C_delay();
	IIC_SCL_H;
	IIC_I2C_delay();
	if(IIC_SDA_read)
	{
    IIC_SCL_L;
	  IIC_I2C_delay();
    return FALSE;
	}
	IIC_SCL_L;
	IIC_I2C_delay();
	return TRUE;
}

void IIC_I2C_WriteByte(u8 SendByte) 
{
	u8 i=8;
	while(i--)
	{
		IIC_SCL_L;
		IIC_I2C_delay();
		if(SendByte&0x80)IIC_SDA_H;  
		else IIC_SDA_L;   
		SendByte<<=1;
		IIC_I2C_delay();
		IIC_SCL_H;
		IIC_I2C_delay();
	}
	IIC_SCL_L;
}  

u8 IIC_I2C_ReadByte(void) 
{ 
	u8 i=8;
	u8 ReceiveByte=0;

	IIC_SDA_H;				
	while(i--)
		{
		ReceiveByte<<=1;      
		IIC_SCL_L;
		IIC_I2C_delay();
		IIC_SCL_H;
		IIC_I2C_delay();	
		if(IIC_SDA_read)
		{
			ReceiveByte|=0x01;
		}
	}
	IIC_SCL_L;
	return ReceiveByte;
} 

