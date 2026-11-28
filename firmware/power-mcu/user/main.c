#include "stm32f0xx.h"
#include "RTL.h"
#include "gpio.h"
#include "iic.h"
#include "MPQ8645.h"
#include "adc.h"

#define POWER_ON_OFF_TIME   200
int power_on_off_key_cnt=0;
int power_on_flag=0;
int power_indicate=0;

void delay_task(int i);

static U32 stk1[128];
static U32 stk2[128];

void main_task (void);
void task_inf_clear(void);
void Ku5p_Power_On_Seq(void);

int main (void) 
{	
	main_task();
}

long task1_run_time=0;
long task2_run_time=0;
int bank13_vot_set=0;
int pcie_power_break=0;
int vccint_mode=0;
void main_task( void )
{
	power_on_flag=0;
	User_Led_Fan_Io_init();
	power_on_off_key_cnt=0;
	Power_On_Seq_Enable_Io_Init();
	Power_Key_Io_Init();
	ADC_Config();
	delay_task(100);
	vccint_mode=0;
	pcie_power_break=0;
	if(Get_PCIE_Power_Value()==0)
	{
		while(1)
		{
			delay_task(50);
			if(Get_Power_Key_Value()==0)
			{			
				power_on_off_key_cnt++;
				if(power_on_off_key_cnt>POWER_ON_OFF_TIME)
				{
					Power_Ctrl_Lock();
					break;
				}
			}
			else power_on_off_key_cnt=0;
		}
	}
	else 
	{
		Power_Ctrl_Lock();
		pcie_power_break=1;
	}
  IIC_Io_Config();
	if(Get_Power_Mode_Value()==0)vccint_mode=0;
	else vccint_mode=1;
	Init_MPQ8645(vccint_mode);
	delay_task(100);
	Ku5p_Power_On_Seq();	
	while(RegularConvData_Tab[0]<26)
	{
		delay_task(10);
		if(pcie_power_break==1)break;
	}
	while (1) 
	{
		if(RegularConvData_Tab[0]<26)	
		{
			power_on_off_key_cnt++;
			GPIO_ResetBits(GPIOA,GPIO_Pin_2);
			if(power_on_off_key_cnt>POWER_ON_OFF_TIME)
				{
					GPIO_SetBits(GPIOB,GPIO_Pin_0);
					GPIO_ResetBits(GPIOB,GPIO_Pin_1);
					while(RegularConvData_Tab[0]<26)delay_task(10);
					NVIC_SystemReset();
				}
		}
		else 
		{
			power_on_off_key_cnt=0;
			GPIO_SetBits(GPIOA,GPIO_Pin_2);
		}
		task2_run_time++;
		delay_task(50);
 	}
}

void Ku5p_Power_On_Seq()
{	
	Power_0v85_on();
	while(Get_Pg1v0()==0);
	GPIO_SetBits(GPIOB,GPIO_Pin_1);//MCU LED1
	Power_1v8_on();
	delay_task(100);
	Power_1v2_on();
	delay_task(100);
	Power_3v3_on();		
	delay_task(100);
	Power_ADJ_on();
	delay_task(100);
	Power_gtavcc_on();
	Power_gtavtt_on();	
	Power_gtaux_on();
	delay_task(500);
	//RESET CHIP
	GPIO_ResetBits(GPIOB,GPIO_Pin_0);//MCU LED1
	GPIO_ResetBits(GPIOA,GPIO_Pin_2);
	delay_task(1000);
	GPIO_SetBits(GPIOA,GPIO_Pin_2);
	GPIO_SetBits(GPIOB,GPIO_Pin_0);//MCU LED1
	Fan_Power_on();
}

void delay_task(int i)
{
	int k=i*500;
	while(k--);
}

