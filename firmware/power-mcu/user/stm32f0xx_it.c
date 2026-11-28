#include "stm32f0xx_it.h"
#include "stm32f0xx_conf.h"

void NMI_Handler(void)
{
}

void HardFault_Handler(void)
{
  while (1)
  {
  }
}


long time1_int_cnt=0;
void TIM1_BRK_UP_TRG_COM_IRQHandler()
{
 if (TIM_GetITStatus(TIM1, TIM_IT_Update) != RESET)
  {
		time1_int_cnt++;
    TIM_ClearITPendingBit(TIM1, TIM_IT_Update);
  }
}
