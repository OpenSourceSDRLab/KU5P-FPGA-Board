module image_sobel_process
        (
            input wire image_valid,//input pixel valid: one pixel value is valid
            input wire [15:0]ram_data,//RGB565 pixel value
            input wire vsync,//input vertical sync, clears the temporary counters at the end of a frame
            output wire sobel_valid,//sobel output data valid
            output wire [7:0]sobel_data,//sobel output value
            input wire vga_sync_clk,//vga input pixel clock
            input wire rstn//module reset
        );
        
parameter VEDIO_X_LENTH=1024;//first define the line length
parameter VEDIO_Y_LENTH=768;//image height
   //pixel counter; after 1 or 2 full lines decide whether the FIFOs may be read or written (see below)
(*mark_debug="true"*)reg [23:0]pix_cnt_reg;    
 wire [7:0]rgb_red;//RGB R
wire [7:0]rgb_green;//RGB G
wire [7:0]rgb_blue;//RGB B

(*mark_debug="true"*)wire [7:0]pix_data_line1;//first image line
(*mark_debug="true"*)wire [7:0]pix_data_line2;//second line
(*mark_debug="true"*)wire [7:0]pix_data_line3;//third line
(*mark_debug="true"*)wire fifo_rd_en1;//fifo1 read enable
(*mark_debug="true"*)wire fifo_rd_en2;//fifo2 read enable

(*mark_debug="true"*)wire fifo_wr_en1;//fifo1 write enable
(*mark_debug="true"*)wire fifo_wr_en2;//fifo2 write enable


wire [17:0]ycbcr_y_tmp;//temporary luminance value
wire [7:0]ycbcr_y;//final luminance output

wire[7:0]fifo1_data_read;//fifo1 read data
wire[7:0]fifo2_data_read;//fifo2 read data
//once FIFO1 and FIFO2 have buffered data the third line is arriving, the 3x3 window can be built and Sobel is valid
assign sobel_valid=(fifo_rd_en1&fifo_rd_en2)?'b1:'b0;
assign  pix_data_line1=fifo2_data_read;//the first line comes from FIFO2: the oldest data, delayed through both FIFOs
assign  pix_data_line2=fifo1_data_read;//the second line comes from FIFO1
assign  pix_data_line3=ycbcr_y;//the third line is the current input


//count pixels while the image is valid; vertical sync clears the counter
always@(posedge vga_sync_clk or negedge rstn)begin
    if(rstn=='b0)begin
        pix_cnt_reg<='b0;
    end
    else begin
        if(image_valid)pix_cnt_reg<=pix_cnt_reg+'d1;
        else if(vsync=='b0)pix_cnt_reg<='d0;
    end
end

//fifo1 read enable: start reading after one line has been buffered
assign fifo_rd_en1=image_valid&((pix_cnt_reg>='d1024)?'b1:'b0);
//fifo2 read enable: start reading after two lines have been buffered
assign fifo_rd_en2=image_valid&((pix_cnt_reg>='d2048)?'b1:'b0);
//fifo1 write whenever data is valid
assign fifo_wr_en1=image_valid;
//fifo2 write only when data is valid and FIFO1 already holds a full line
assign fifo_wr_en2=image_valid&((pix_cnt_reg>='d1024)?'b1:'b0);


//RGB565 expand to RGB888, pad the low bits with 0.
assign rgb_red=  {ram_data[4:0],3'b000};
assign rgb_green={ram_data[10:5],2'b00};
assign rgb_blue= {ram_data[15:11],3'b000};

//conversion coefficients scaled by 1024; see the RGB to YCbCr conversion formula. Sobel uses the Y component
parameter KYR=306;
parameter KYG=601;
parameter KYB=116;
parameter OFFSET_Y=0;
//only Y is calculated here
assign ycbcr_y_tmp=KYR*rgb_red+KYG*rgb_green+KYB*rgb_blue+OFFSET_Y;
assign ycbcr_y=ycbcr_y_tmp[17:10];//divide by 1024 because the coefficients were multiplied by 1024
//3X3 sliding register matrix
reg[7:0]pix_reg11;
reg[7:0]pix_reg12;
reg[7:0]pix_reg13;

reg[7:0]pix_reg21;
reg[7:0]pix_reg22;
reg[7:0]pix_reg23;

reg[7:0]pix_reg31;
reg[7:0]pix_reg32;
reg[7:0]pix_reg33;

//sobel the result is |gx| + |gy|; keep the low 7 bits and invert, so strong edges show black and flat areas white (pencil-sketch effect)
assign sobel_data=255-(gx_tmp[6:0]+gy_tmp[6:0]);

(*mark_debug="true"*)wire [12:0]gx_tmp;
(*mark_debug="true"*)wire [12:0]gy_tmp;

(*mark_debug="true"*)reg [12:0]gx_reg;
(*mark_debug="true"*)reg [12:0]gy_reg;

//the x/y derivatives below must be checked by their sign bit and made absolute, because they can be negative and
//adding them as unsigned numbers would be wrong, so the sign bit is handled manually
assign gx_tmp=gx_reg[12]?('d8192-gx_reg):gx_reg;//absolute value: check the top bit
assign gy_tmp=gy_reg[12]?('d8192-gy_reg):gy_reg;//absolute value: check the top bit

//3x3 sliding register logic: delay the three lines by three cycles to build the window
always@(posedge vga_sync_clk or negedge rstn)begin
    if(rstn=='b0)begin
        gx_reg<='d0;
        gy_reg<='d0;
        pix_reg11<='d0; pix_reg12<='d0; pix_reg13<='d0;
        pix_reg21<='d0; pix_reg22<='d0; pix_reg23<='d0;
        pix_reg31<='d0; pix_reg32<='d0; pix_reg33<='d0;    
    end
    else begin
        pix_reg13<=pix_reg12; pix_reg12<=pix_reg11;pix_reg11<=pix_data_line1;
        pix_reg23<=pix_reg22; pix_reg22<=pix_reg21;pix_reg21<=pix_data_line2;
        pix_reg33<=pix_reg32; pix_reg32<=pix_reg31;pix_reg31<=pix_data_line3;
        gx_reg<=(pix_reg33+(pix_reg23+pix_reg23)+pix_reg13)-(pix_reg11+(pix_reg21+pix_reg21)+pix_reg31);
        gy_reg<=(pix_reg11+(pix_reg12+pix_reg12)+pix_reg13)-(pix_reg31+(pix_reg32+pix_reg32)+pix_reg33);
    end
end

//fifo1
fifo_generator_0 fifo_generator_0_inst1
                 (
                 .clk(vga_sync_clk),
                 .srst(~vsync),
                 .din(pix_data_line3),
                 .wr_en(fifo_wr_en1),
                 .rd_en(fifo_rd_en1),
                 .dout(fifo1_data_read),
                 .full(),
                 .empty()
                 );
//fifo2
fifo_generator_0 fifo_generator_0_inst2
                 (
                 .clk(vga_sync_clk),
                 .srst(~vsync),
                 .din(pix_data_line2),
                 .wr_en(fifo_wr_en2),
                 .rd_en(fifo_rd_en2),
                 .dout(fifo2_data_read),
                 .full(),
                 .empty()
                 );                           
endmodule
