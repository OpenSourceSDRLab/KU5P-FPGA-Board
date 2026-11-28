#define TRUE 1
#define FALSE 0
#define u8 unsigned char

#define IIC_SCL_H          GPIO_SetBits(GPIOB, GPIO_Pin_8)
#define IIC_SCL_L          GPIO_ResetBits(GPIOB, GPIO_Pin_8)
#define IIC_SDA_H       	 GPIO_SetBits(GPIOA, GPIO_Pin_1)
#define IIC_SDA_L          GPIO_ResetBits(GPIOA, GPIO_Pin_1)
#define IIC_SCL_read       GPIO_ReadInputDataBit(GPIOB, GPIO_Pin_8)
#define IIC_SDA_read       GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_1)


void IIC_Io_Config(void);
void IIC_I2C_delay(void);
u8 IIC_I2C_Start(void);
void IIC_I2C_Stop(void);
void IIC_I2C_Ack(void);
void IIC_I2C_NoAck(void);
u8 IIC_I2C_WaitAck(void) ;
void IIC_I2C_WriteByte(u8 SendByte) ;
u8 IIC_I2C_ReadByte(void) ;
