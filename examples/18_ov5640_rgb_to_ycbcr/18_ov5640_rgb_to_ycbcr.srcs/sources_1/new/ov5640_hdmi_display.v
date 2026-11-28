module ov5640_hdmi_display
(
//system clock and reset
   input   wire	        clk,//default 50mhz
   input   wire        rst_n,	//reset n
   //camera interface signals
   output  wire        cmos_scl1,         //cmos i2c clock
   inout   wire        cmos_sda1,         //cmos i2c data
   output  wire        cmos_reset1,       //cmos reset
   input   wire        cmos_vsync1,       //cmos vsync
   input   wire        cmos_href1,        //cmos hsync refrence
   input   wire        cmos_pclk1,        //cmos pxiel clock
   input   wire [7:0]  cmos_data1,        //cmos data
   
   output wire cmos_conf_done1,//only indicates that camera configuration is complete
    //HDMI interface signals
    output       tmds_clk_p,    // TMDS clock channel
    output       tmds_clk_n,
    output [2:0] tmds_data_p,   // TMDS data channel
    output [2:0] tmds_data_n,
    output wire      hdmi_en
    );
    assign hdmi_en =1'b1;//enable the HDMI output power
    
    wire cmos_vedio_clk1;//16-bit RGB565 output pixel clock of the camera
    wire [15:0]cmos_vedio_data1;//assembled RGB565 pixel data from the camera
    reg [20:0]write_addr_ram_reg;//RAM write address register for the pixels
    wire [15:0]ram_read_port_data;//RAM read address for the VGA display

//power-on reset: drive the camera reset low
power_on_reset	power_on_reset_inst1
    (
	.clk(clk),
	.reset_n(rst_n),	
	.camera_rstn(cmos_reset1)
    );

//camera register configuration module: configuration state machine and SCCB driver timing
ov5640_reg_config	ov5640_reg_config_inst1(
	.clk(clk),
	.camera_rstn(cmos_reset1),	
	.i2c_sclk(cmos_scl1),
	.i2c_sdat(cmos_sda1),
	.reg_conf_done(cmos_conf_done1)
); 
//camera interface timing conversion: 8-bit data to 16-bit RGB565
ov5640_capture ov5640_capture_inst1
                (
                .rstn(cmos_reset1),
                .init_done_flag(cmos_conf_done1),
                .cmos_pclk(cmos_pclk1),
                .cmos_data_in(cmos_data1),
                .cmos_vsync(cmos_vsync1),
                .cmos_href(cmos_href1),
                .cmos_oclk(cmos_vedio_clk1),
                .cmos_odata(cmos_vedio_data1),
                .data_valid(cmos_vedio_wen1)
                );
//VGA driver timing clocks
wire clk_148p5MHz;//VGA pixel reference clock
wire clk_742p5MHz;  // 74p25  x 5 HDMI TMDS serial clock for encoding
wire locked;//PLL lock signal
//clock module generating the VGA clock from the 50 MHz input
clk_wiz_0 clk_wiz_0_inst(
    .clk_out1(clk_148p5MHz),
    .clk_out2(clk_742p5MHz),
    .locked(locked),
    .clk_in1(clk),
    .resetn(rst_n)
);

wire ready;//VGA HDMI conversion IP ready
(*mark_debug="true"*) wire Hsync;
(*mark_debug="true"*) wire Vsync;

(*mark_debug="true"*)wire [7:0] Red;
(*mark_debug="true"*)wire [7:0] Green;
(*mark_debug="true"*)wire [7:0] Blue;
//final 8-bit Y, CB, CR outputs
wire [7:0]ycbcr_y;
wire [7:0]ycbcr_cb;
wire [7:0]ycbcr_cr;
//widened for the calculation to avoid overflow
wire [17:0]ycbcr_y_tmp;
wire [17:0]ycbcr_cb_tmp;
wire [17:0]ycbcr_cr_tmp;
//conversion coefficients scaled by 1024 and rounded: take the standard conversion formula and multiply the coefficients by 1024
parameter KYR=306;
parameter KYG=601;
parameter KYB=116;
parameter OFFSET_Y=0;

parameter KCBR=-173;
parameter KCBG=-339;
parameter KCBB=512;
parameter OFFSET_CB=131000;

parameter KCRR=512;
parameter KCRG=-428;
parameter KCRB=-83;
parameter OFFSET_CR=131000;
//for calculate
//YCbCr cannot be fed to HDMI directly
//only Y is used, shown on another HDMI output in black and white; Y has to drive all three RGB inputs
//only the CB and CR calculation is shown here

assign ycbcr_y_tmp=KYR*Red+KYG*Green+KYB*Blue+OFFSET_Y;
assign ycbcr_cb_tmp=KCBR*Red+KCBG*Green+KCBB*Blue+OFFSET_CB;
assign ycbcr_cr_tmp=KCRR*Red+KCRG*Green+KCRB*Blue+OFFSET_CR;

assign ycbcr_y=ycbcr_y_tmp[17:10];
assign ycbcr_cb=ycbcr_cb_tmp[17:10];
assign ycbcr_cr=ycbcr_cr_tmp[17:10];

    //VGA HDMI encoder module
    hdmi_transmitter hdmi_transmitter_inst(
    .pclk           (clk_148p5MHz),
    .pclk_x5        (clk_742p5MHz),
    .rst_n          (rst_n),
                
    .video_din      ({ycbcr_y, ycbcr_y, ycbcr_y}),//RGB all three components are Y
    .video_hsync    (Hsync), 
    .video_vsync    (Vsync),
    .video_de       (ready),
                
    .tmds_clk_p     (tmds_clk_p),
    .tmds_clk_n     (tmds_clk_n),
    .tmds_data_p    (tmds_data_p),
    .tmds_data_n    (tmds_data_n)
    );
//the code below builds the RAM address for reading image data
wire [20:0]read_addr_ram;
wire [15:0]vga_pix_data;
wire [10:0]pix_x;
wire [10:0]pix_y;

reg [10:0]x_reg;
reg [10:0]y_reg;
assign read_addr_ram={y_reg[9:0],x_reg[9:0]};//the address combines row and column; each line has 1024 entries
 //these parameters count the active area of the camera image
 parameter VEDIO_X_LENTH=1024;
 parameter VEDIO_Y_LENTH=720;
 parameter VEDIO_X_START=0;
 parameter VEDIO_Y_START=0;
 parameter VEDIO_X_END=VEDIO_X_START+VEDIO_X_LENTH;
 parameter VEDIO_Y_END=VEDIO_Y_START+VEDIO_Y_LENTH;
//flag for the active display area and the logic that generates it
 reg image_valid_flag_reg;
 always@(posedge clk_148p5MHz or negedge rst_n) begin
    if(rst_n=='b0)begin
        x_reg<='d0;
        y_reg<='d0;
        image_valid_flag_reg<='b0;
    end
    else begin
        if(Vsync=='b0)begin
            x_reg<='d0;
            y_reg<='d0;
        end
        else begin
            if(ready)begin
                if((pix_x>=VEDIO_X_START)&&(pix_x<VEDIO_X_END))x_reg<=pix_x-VEDIO_X_START;
                if((pix_y>=VEDIO_Y_START)&&(pix_y<VEDIO_Y_END))y_reg<=VEDIO_Y_END-(pix_y-VEDIO_Y_START);
                if((pix_x>=VEDIO_X_START)&&(pix_x<VEDIO_X_END)&&(pix_y>=VEDIO_Y_START)&&(pix_y<VEDIO_Y_END))image_valid_flag_reg<='b1;
                else image_valid_flag_reg<='b0;
            end
        end
    end
 end
 
 //inside the active area show the camera image, otherwise show black
 assign vga_pix_data=(image_valid_flag_reg=='b1)? ram_read_port_data:'d0;
 vga_driver vga_driver_inst(
	.clk(clk_148p5MHz),           //pixel clock
	.rstn(rst_n),           //reset signal high active
	.hs(Hsync),            //horizontal synchronization
	.vs(Vsync),            //vertical synchronization
	.ready(ready),            //video valid
	.rgb_r(Red),         //video red data
	.rgb_g(Green),         //video green data
	.rgb_b(Blue),          //video blue data
	.vedio_rgb565(vga_pix_data),
	.x_addr(pix_x),
	.y_addr(pix_y)
);
//write address logic for the captured image
    always@(posedge cmos_pclk1 or negedge rst_n)begin
        if(rst_n=='b0)begin
            write_addr_ram_reg<='b0;
        end
        else begin
            if(cmos_vsync1=='b1)begin
                write_addr_ram_reg<='d0;
            end
            else if(cmos_vedio_clk1=='b1)begin
                write_addr_ram_reg<=write_addr_ram_reg+'d1;
            end
        end
    end         
    
//frame buffer RAM: port A writes the captured image, port B reads it for VGA display
    blk_mem_gen_0 blk_mem_gen_0_inst1
    (
    .clka(cmos_pclk1),
    .ena('b1),	
    .wea(cmos_vedio_wen1), 
    .addra(write_addr_ram_reg),
    .dina(cmos_vedio_data1), 
    .clkb(clk_148p5MHz), 
    .enb('b1), 
    .addrb(read_addr_ram),
    .doutb(ram_read_port_data)
    );

endmodule
