#include "stdio.h"
#include "ap_int.h"
#define CLK_FREQ  10
void hls_led_stream_ip(ap_int<6> &led)
{
	#pragma HLS interface ap_none port=led
	#pragma HLS interface ap_ctrl_none port=return
	static int led_number=0;
	static long cnt_reg=0;
	if(cnt_reg<CLK_FREQ)cnt_reg++;
	else
	{
		cnt_reg=0;
		if(led_number<5)led_number++;
		else led_number=0;
	}
	switch(led_number)
	{
		case 0:led=0x01;break;
		case 1:led=0x02;break;
		case 2:led=0x04;break;
		case 3:led=0x08;break;
		case 4:led=0x10;break;
		case 5:led=0x20;break;
		default:break;
	}
}
