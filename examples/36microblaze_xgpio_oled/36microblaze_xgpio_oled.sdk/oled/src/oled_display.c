#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "oled096_driver.h"
#include "oled_code_tab.h"
int count=0; // number shown on the display
int main()
{
    init_platform();
    LCD_Init(); // initialise the OLED
    while(1)
    {
    	LCD_P8x16Str(0,0,"OpenSourceSDRLab"); // brand line (16 chars x 8 px)
		sleep(1);
		clear_display_area(0,0,128,8); // clear the screen
    	dis_int16_num(0,0,count); // large-font counter
    	count++;
		sleep(1);
		clear_display_area(0,0,128,8);
		LCD_P8x16Str(0,0,"test str");
		sleep(1);
    }
    cleanup_platform();
    return 0;
}
