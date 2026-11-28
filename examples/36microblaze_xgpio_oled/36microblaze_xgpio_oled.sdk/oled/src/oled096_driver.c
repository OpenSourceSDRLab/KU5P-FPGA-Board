/*
 * oled096_driver.c
 *
 * Copyright (c) OpenSourceSDRLab
 * https://www.opensourcesdrlab.com
 */
#include "oled096_driver.h"
#include "oled_code_tab.h"
XGpio sdaInst;
XGpio sclInst;
XGpio dcInst;
XGpio rstInst;

#define		SCL_L		XGpio_DiscreteWrite(&sclInst, 1, 0)
#define		SCL_H		XGpio_DiscreteWrite(&sclInst, 1, 1)

#define     SDA_L		XGpio_DiscreteWrite(&sdaInst, 1, 0)
#define     SDA_H		XGpio_DiscreteWrite(&sdaInst, 1, 1)

#define 	DC_L	    XGpio_DiscreteWrite(&dcInst, 1, 0)
#define 	DC_H	    XGpio_DiscreteWrite(&dcInst, 1, 1)

#define 	RST_L		XGpio_DiscreteWrite(&rstInst, 1, 0)
#define 	RST_H		XGpio_DiscreteWrite(&rstInst, 1, 1)

#define XLevelL		0x00
#define XLevelH		0x10
#define XLevel	    ((XLevelH&0x0F)*16+XLevelL)
#define Max_Column	128
#define Max_Row		64
#define	Brightness	0xCF
#define X_WIDTH 128
#define Y_WIDTH 64



void GPIO_OLED_INIT()
{
    int status;
	status = XGpio_Initialize(&sdaInst, OLED_SDA_DEVICE_ID); // initial KEY
	if(status != XST_SUCCESS) return XST_FAILURE;
	status = XGpio_Initialize(&sclInst, OLED_SCL_DEVICE_ID); // initial KEY
	if(status != XST_SUCCESS) return XST_FAILURE;
	status = XGpio_Initialize(&dcInst, OLED_DC_DEVICE_ID); // initial KEY
	if(status != XST_SUCCESS) return XST_FAILURE;
	status = XGpio_Initialize(&rstInst, OLED_RST_DEVICE_ID); // initial KEY
	if(status != XST_SUCCESS) return XST_FAILURE;

	XGpio_SetDataDirection(&sdaInst, 1, 0); // set output
	XGpio_SetDataDirection(&sclInst, 1, 0);  // set output
	XGpio_SetDataDirection(&dcInst, 1, 0);   // set output
	XGpio_SetDataDirection(&rstInst, 1, 0);  // set output

	XGpio_DiscreteWrite(&sdaInst, 1, 0x0);
	XGpio_DiscreteWrite(&sclInst, 1, 0x0);
	XGpio_DiscreteWrite(&dcInst, 1, 0x0);
	XGpio_DiscreteWrite(&rstInst, 1, 0x0);
}
/*********************LCD ?1 ms delay ************************************/
void delay_oled(unsigned int num)
{
	int tmp_count=0;
	tmp_count=num*10;
	while(tmp_count)
	{
		tmp_count--;
	}
	return;
}
/*********************LCDD OLED write Y ************************************/
void LCD_WrDat(unsigned char dat)
{
	unsigned char i;
	DC_H;
	for(i=0;i<8;i++)
	{
		if((dat << i) & 0x80)
		{SDA_H;}
		else SDA_L;
		SCL_L;
		SCL_H;
	}
}
/*********************LCDD OLED set position ************************************/
void LCD_WrCmd(unsigned char cmd)
{
unsigned char i;
	DC_L;
	for(i=0;i<8;i++) //OLED write: set position, then write data
	{
		if((cmd << i) & 0x80)
		{SDA_H;}
		else  SDA_L;
		SCL_L;
		SCL_H;
	}
}
/*********************LCD OLED clear screen ************************************/
void LCD_Set_Pos(unsigned char x, unsigned char y)
{
	LCD_WrCmd(0xb0+y);
	LCD_WrCmd(((x&0xf0)>>4)|0x10);
	LCD_WrCmd((x&0x0f)|0x01);
}
/*********************LCD OLED fill ************************************/
void LCD_Fill(unsigned char bmp_dat)
{
	unsigned char y,x;
	for(y=0;y<8;y++)
	{
	LCD_WrCmd(0xb0+y);
	LCD_WrCmd(0x01);
	LCD_WrCmd(0x10);
	for(x=0;x<X_WIDTH;x++)
	LCD_WrDat(bmp_dat);
	}
}
/*********************LCD?OLED display ************************************/
void LCD_CLS(void)
{
	unsigned char y,x;
	for(y=0;y<8;y++)
	{
		LCD_WrCmd(0xb0+y);
		LCD_WrCmd(0x01);
		LCD_WrCmd(0x10);
		for(x=0;x<X_WIDTH;x++)
		LCD_WrDat(0);
	}
}
/*********************OLED SSD13063?OLED show ************************************/
void LCD_Init(void)
{

	GPIO_OLED_INIT();

	SCL_H;
	delay_oled(100);
	RST_L;
	delay_oled(50000);
	RST_H;     //
	delay_oled(100);

	LCD_WrCmd(0xae);
	LCD_WrCmd(0x00);
	LCD_WrCmd(0x10);
	LCD_WrCmd(0x40);
	LCD_WrCmd(0xB0);
	LCD_WrCmd(0x81);
	LCD_WrCmd(0xFF);
	LCD_WrCmd(0xA1);
	LCD_WrCmd(0xa6);
	LCD_WrCmd(0xA8);
	LCD_WrCmd(0x3f);
	LCD_WrCmd(0xC8);
	LCD_WrCmd(0xD3);
	LCD_WrCmd(0x00);
	LCD_WrCmd(0xD5);//--set divide ratio, Set Clock as 100 Frames/Sec
	LCD_WrCmd(0x80);//--set pre-charge period
	LCD_WrCmd(0xD8);//Set Pre-Charge as 15 Clocks & Discharge as 1 Clock
	LCD_WrCmd(0x05);//--set com pins hardware configuration
	LCD_WrCmd(0xD9);
	LCD_WrCmd(0xF1);//--set vcomh
	LCD_WrCmd(0xDA);//Set VCOM Deselect Level
	LCD_WrCmd(0x12);//-Set Page Addressing Mode (0x00/0x01/0x02)  OLED show 128*32 LCD_WrCmd(0x02);
	LCD_WrCmd(0xDB);//
	LCD_WrCmd(0x30);//--set Charge Pump enable/disable
	LCD_WrCmd(0x8D);//--set(0x10) disable
	LCD_WrCmd(0x14);// Disable Entire Display On (0xa4/0xa5)
	LCD_WrCmd(0xaf);//--turn on oled panel
	LCD_Fill(0x00);  //

}

void oled_dis_off()
{
  LCD_WrCmd(0xae);//show bitmap
}

void oled_dis_on()
{
 LCD_WrCmd(0Xaf); //show string
}
void LCD_P8x16Str(unsigned char x, unsigned char y,unsigned char ch[])
{
	unsigned char c=0,i=0,j=0;
	while (ch[j]!='\0')
	{
		c =ch[j]-32;
		if(x>120){x=0;y++;}
		LCD_Set_Pos(x,y);
		for(i=0;i<8;i++)
		LCD_WrDat(F8X16[c*16+i]);
		LCD_Set_Pos(x,y+1);
		for(i=0;i<8;i++)
		LCD_WrDat(F8X16[c*16+i+8]);
		x+=8;
		j++;
	}
}

void LCD_P16x16Ch(unsigned char x, unsigned char y, unsigned char N)
{
	unsigned char wm=0;
	unsigned int adder=32*N;  //
	LCD_Set_Pos(x , y);
	for(wm = 0;wm < 16;wm++)  //
	{
		LCD_WrDat(F8X16[adder]);
		adder += 1;
	}
	LCD_Set_Pos(x,y + 1);
	for(wm = 0;wm < 16;wm++) //
	{
		LCD_WrDat(F8X16[adder]);
		adder += 1;
	}
}


void Draw_BMP(unsigned char x0, unsigned char y0,unsigned char x1, unsigned char y1,const unsigned char bmp[])
{
 unsigned int j=0;
 unsigned char x,y;

  if(y1%8==0) y=y1/8;
  else y=y1/8+1;
	for(y=y0;y<y1;y++)
	{
		LCD_Set_Pos(x0,y);
    for(x=x0;x<x1;x++)
	    {
	    	LCD_WrDat(bmp[j++]);
	    }
	}
}



void clear_display_area(unsigned char x0, unsigned char y0,unsigned char x1, unsigned char y1)
{
 unsigned int j=0;
 unsigned char x,y;

  if(y1%8==0) y=y1/8;
  else y=y1/8+1;
	for(y=y0;y<y1;y++)
	{
		LCD_Set_Pos(x0,y);
    for(x=x0;x<x1;x++)
	    {
	    	LCD_WrDat(0x00);
	    }
	}
}


void display_blk_str(unsigned char x,unsigned char y,unsigned char *data,short period)
{
	static unsigned char dis_flag=0;
	static short blk_cnt=0;
	blk_cnt++;
	if(blk_cnt>period)
	{
		blk_cnt=0;
		if(dis_flag==0)dis_flag=1;
		else if(dis_flag==1)dis_flag=0;
	}
	if(dis_flag==1)LCD_P8x16Str(x,y,data);
	else if(dis_flag==0)LCD_P8x16Str(x,y,"   ");
}
void LCD_P16x32(unsigned char x, unsigned char y, unsigned char N)
{
	unsigned char wm=0;
	unsigned int adder=64*N;  //
	LCD_Set_Pos(x , y);
	for(wm = 0;wm < 16;wm++)  //
	{
	LCD_WrDat(F16X32[adder]);
	adder += 1;
	}
	LCD_Set_Pos(x,y + 1);
	for(wm = 0;wm < 16;wm++) //
	{
	LCD_WrDat(F16X32[adder]);
	adder += 1;
	}
	LCD_Set_Pos(x,y + 2);
	for(wm = 0;wm < 16;wm++) //
	{
	LCD_WrDat(F16X32[adder]);
	adder += 1;
	}
	LCD_Set_Pos(x,y + 3);
	for(wm = 0;wm < 16;wm++) //
	{
	LCD_WrDat(F16X32[adder]);
	adder += 1;
	}
}

void dis_int16_num(int x,int y,unsigned int num)
{
  int a[5]={0};
  a[0]=num/10000;
  a[1]=(num/1000)%10;
  a[2]=(num/100)%10;
  a[3]=(num/10)%10;
  a[4]=num%10;
  LCD_P16x32(x+0,y,a[0]);
  LCD_P16x32(x+18,y,a[1]);
  LCD_P16x32(x+36,y,a[2]);
  LCD_P16x32(x+54,y,a[3]);
  LCD_P16x32(x+72,y,a[4]);
}
