#include "stdio.h"
#include "ap_int.h"

extern void  hls_led_stream_ip(ap_int<6> &led);
int main(void)
{
	int i=0;
	unsigned int tmp_print_data=0;
	ap_int<6> led=0;
	for(i=0;i<1000;i++)
	{
		hls_led_stream_ip(led);
		tmp_print_data=led&0xff;
		printf("i=%d,led=%d\r\n",i,tmp_print_data);
	}
	return 0;
}
