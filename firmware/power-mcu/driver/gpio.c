#include "stm32f0xx.h"
#include "gpio.h"
#include "stm32f0xx_conf.h"
#include "rtl.h"

void User_Led_Fan_Io_init()
{
  GPIO_InitTypeDef        GPIO_InitStructure;
  RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOA, ENABLE);
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOB, ENABLE);
  GPIO_InitStructure.GPIO_Pin = GPIO_Pin_10;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_OUT;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_PP;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_NOPULL;
  GPIO_Init(GPIOA, &GPIO_InitStructure);
	
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_0|GPIO_Pin_1;
	GPIO_Init(GPIOB, &GPIO_InitStructure);
	GPIO_SetBits(GPIOB,GPIO_Pin_0);
}

void Blk_Led_1(int period)
{
	static unsigned char led_reverse=0;
	static int led_cnt=0;
	led_cnt++;
	if(led_cnt>period)
	{	
		led_cnt=0;
		led_reverse=~led_reverse;
	}
	if(led_reverse==0)GPIO_SetBits(GPIOB,GPIO_Pin_0);
	else GPIO_ResetBits(GPIOB,GPIO_Pin_0);
}

void Blk_Led_2(int period)
{
	static unsigned char led_reverse=0;
	static int led_cnt=0;
	led_cnt++;
	if(led_cnt>period)
	{	
		led_cnt=0;
		led_reverse=~led_reverse;
	}
	if(led_reverse==0)GPIO_SetBits(GPIOB,GPIO_Pin_1);
	else GPIO_ResetBits(GPIOB,GPIO_Pin_1);
}

void Power_On_Seq_Enable_Io_Init()
{
	GPIO_InitTypeDef        GPIO_InitStructure;
  RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOA, ENABLE);
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOB, ENABLE);
  GPIO_InitStructure.GPIO_Pin = GPIO_Pin_2|GPIO_Pin_7|GPIO_Pin_9|GPIO_Pin_10|GPIO_Pin_12|GPIO_Pin_15;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_OUT;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_PP;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_UP;
  GPIO_Init(GPIOA, &GPIO_InitStructure);
	GPIO_InitStructure.GPIO_Pin = GPIO_Pin_3|GPIO_Pin_4|GPIO_Pin_5|GPIO_Pin_6|GPIO_Pin_7;
  GPIO_Init(GPIOB, &GPIO_InitStructure);
}

void Power_Key_Io_Init()
{
	GPIO_InitTypeDef        GPIO_InitStructure;
  RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOA, ENABLE);
	RCC_AHBPeriphClockCmd(RCC_AHBPeriph_GPIOB, ENABLE);
  GPIO_InitStructure.GPIO_Pin = GPIO_Pin_6|GPIO_Pin_11;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_IN;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_OD;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_UP;
  GPIO_Init(GPIOA, &GPIO_InitStructure);
	
	 GPIO_InitStructure.GPIO_Pin = GPIO_Pin_2;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_IN;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_OD;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_NOPULL;
  GPIO_Init(GPIOB, &GPIO_InitStructure);
	
  GPIO_InitStructure.GPIO_Pin = GPIO_Pin_9;
  GPIO_InitStructure.GPIO_Mode = GPIO_Mode_OUT;
  GPIO_InitStructure.GPIO_OType = GPIO_OType_PP;
  GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;
  GPIO_InitStructure.GPIO_PuPd = GPIO_PuPd_NOPULL;
  GPIO_Init(GPIOA, &GPIO_InitStructure);
}

int Get_Power_Key_Value()
{
	return GPIO_ReadInputDataBit(GPIOA,GPIO_Pin_11);
}
int Get_PCIE_Power_Value()
{
	return GPIO_ReadInputDataBit(GPIOB,GPIO_Pin_2);
}

int Get_Power_Mode_Value()
{
	return GPIO_ReadInputDataBit(GPIOA,GPIO_Pin_6);
}

int Get_Pg1v0()
{
	return GPIO_ReadInputDataBit(GPIOA,GPIO_Pin_0);
}

void Power_0v85_on()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_3);
}

void Power_1v8_on()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_6);
}

void Power_1v2_on()
{
	GPIO_SetBits(GPIOA,GPIO_Pin_15);
}

void Power_3v3_on()
{
	GPIO_SetBits(GPIOA,GPIO_Pin_12);
}

void Power_gtavtt_on()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_4);
}

void Power_gtavcc_on()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_5);
}

void Power_gtaux_on()
{
	GPIO_SetBits(GPIOA,GPIO_Pin_7);
}

void Power_ADJ_on()
{
	GPIO_SetBits(GPIOB,GPIO_Pin_7);
}

void Fan_Power_on()
{
	GPIO_SetBits(GPIOA,GPIO_Pin_10);
}

void Fan_Power_off()
{
	GPIO_ResetBits(GPIOA,GPIO_Pin_10);
}

void Power_Ctrl_Lock()
{
	GPIO_SetBits(GPIOA,GPIO_Pin_9);
}

void Power_Ctrl_Unlock()
{
	GPIO_ResetBits(GPIOA,GPIO_Pin_9);
}



