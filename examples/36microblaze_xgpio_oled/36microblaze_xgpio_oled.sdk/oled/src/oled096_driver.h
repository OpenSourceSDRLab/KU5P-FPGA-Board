/*
 * oled096_driver.h
 *
 * Copyright (c) OpenSourceSDRLab
 * https://www.opensourcesdrlab.com
 */
#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xgpio.h"
#include "xparameters.h"
#include <unistd.h> // usleep()
#include <stdbool.h>  // bool
#ifndef SRC_OLED096_DRIVER_H_
#define SRC_OLED096_DRIVER_H_

#define OLED_SDA_DEVICE_ID XPAR_AXI_GPIO_3_DEVICE_ID
#define OLED_SCL_DEVICE_ID XPAR_AXI_GPIO_2_DEVICE_ID
#define OLED_DC_DEVICE_ID  XPAR_AXI_GPIO_1_DEVICE_ID
#define OLED_RST_DEVICE_ID XPAR_AXI_GPIO_0_DEVICE_ID

void LCD_Init(void);
void LCD_P8x16Str(unsigned char x, unsigned char y,unsigned char ch[]);
void dis_int16_num(int x,int y,unsigned int num);
#endif /* SRC_OLED096_DRIVER_H_ */
