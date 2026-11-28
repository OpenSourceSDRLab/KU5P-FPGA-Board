void Bank13_Power_Ctrl_Io_Init(void);
void Power_Key_Io_Init(void);
void Power_Io_init(void);
void Power_Ctrl_On(void);
void Power_Ctrl_Off(void);
int Get_Power_Key(void);
int Get_Bank13_Set(void);
void Set_Bank13_Vot(int ch);
void User_Led_Fan_Io_init(void);
void Blk_Led_1(int period);
void Blk_Led_2(int period);


void Power_On_Seq_Enable_Io_Init(void);
int Get_Power_Key_Value(void);
int Get_Power_Mode_Value(void);
int Get_PCIE_Power_Value(void);
void Power_0v85_on(void);
void Power_1v8_on(void);
void Power_1v2_on(void);
void Power_3v3_on(void);
void Power_gtavtt_on(void);
void Power_gtavcc_on(void);
void Power_gtaux_on(void);
void Power_gta1v8_on(void);
void Power_ADJ_on(void);

void Fan_Power_on(void);
void Fan_Power_off(void);
int Get_Pg1v0(void);
void Power_Ctrl_Lock(void);
void Power_Ctrl_Unlock(void);