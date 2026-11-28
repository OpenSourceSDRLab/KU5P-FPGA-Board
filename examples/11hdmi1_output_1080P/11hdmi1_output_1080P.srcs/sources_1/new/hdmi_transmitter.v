module hdmi_transmitter(
    input        pclk,           // pixel clock
    input        pclk_x5,        // pixel clock x5
    input        rst_n,        // reset
    
    input [23:0] video_din,      // RGB888 video in
    input        video_hsync,    // hsync data
    input        video_vsync,    // vsync data
    input        video_de,       // data enable
    
    output       tmds_clk_p,    // TMDS clock channel
    output       tmds_clk_n,
    output [2:0] tmds_data_p,   // TMDS data channel
    output [2:0] tmds_data_n
    );
    
//parallel data
wire [9:0]  red_10bit;
wire [9:0]  green_10bit;
wire [9:0]  blue_10bit;
wire [9:0]  clk_10bit;  
  
assign clk_10bit = 10'b1111100000;
//encode the three colour channels
encoder_hdmi encoder_hdmi_inst1 (
    .clkin      (pclk),
    .rst_n	    (rst_n),
    
    .din		(video_din[7:0]),
    .c0			(1'b0),
    .c1			(1'b0),
    .de			(video_de),
    .dout		(red_10bit)
    ) ;
encoder_hdmi encoder_hdmi_inst2 (
    .clkin      (pclk),
    .rst_n	    (rst_n),
    
    .din        (video_din[15:8]),
    .c0			(video_hsync),
    .c1			(video_vsync),
    .de			(video_de),
    .dout		(green_10bit)
    ) ;

encoder_hdmi encoder_hdmi_inst3 (
    .clkin      (pclk),
    .rst_n	    (rst_n),
    
    .din		(video_din[23:16]),
    .c0			(1'b0),
    .c1			(1'b0),
    .de			(video_de),
    .dout		(blue_10bit)
    ) ;
//serialise the encoded data
serializer serializer_inst1(
    .rst_n              (rst_n),       // reset 
    .paralell_clk       (pclk),                //pix clk
    .serial_clk_5x      (pclk_x5),             // serial clk= 5x pix_clk
    .paralell_data      (blue_10bit),          // data in

    .data_p    (tmds_data_p[0]),
    .data_n    (tmds_data_n[0])
    );    
serializer serializer_inst2(
    .rst_n              (rst_n),
    .paralell_clk       (pclk),
    .serial_clk_5x      (pclk_x5),// serial clk= 5x pix_clk
    .paralell_data      (green_10bit),

    .data_p    (tmds_data_p[1]),
    .data_n    (tmds_data_n[1])
    );
serializer serializer_inst3(
    .rst_n              (rst_n),
    .paralell_clk       (pclk),
    .serial_clk_5x      (pclk_x5),// serial clk= 5x pix_clk
    .paralell_data      (red_10bit),

    .data_p    (tmds_data_p[2]),
    .data_n    (tmds_data_n[2])
    );    
serializer serializer_inst4(
    .rst_n              (rst_n),
    .paralell_clk       (pclk),
    .serial_clk_5x      (pclk_x5),// serial clk= 5x pix_clk
    .paralell_data      (clk_10bit),

    .data_p    (tmds_clk_p),
    .data_n    (tmds_clk_n)
    );

endmodule