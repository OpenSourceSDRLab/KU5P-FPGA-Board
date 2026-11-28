module  hdmi_colorbar_top(
    input        clk,    
    input        rst_n,
    
    output       tmds_clk_p,    // TMDS clock channel
    output       tmds_clk_n,
    output [2:0] tmds_data_p,   // TMDS data channel
    output [2:0] tmds_data_n,
    output hdmi_en
);
assign hdmi_en=1'b1;
//wire define
wire          pixel_clk;
wire          pixel_clk_5x;
wire          video_hs;
wire          video_vs;
wire          video_de;
wire  [23:0]  video_rgb;

clk_wiz_0  clk_wiz_0_inst(
    .clk_in1        (clk),
    .clk_out1       (pixel_clk),        //pixel clock
    .clk_out2       (pixel_clk_5x),     //5 x pixel clock
    .resetn          (rst_n), 
    .locked         ()
);

 vga_driver vga_driver_inst(
	.clk(pixel_clk),           //pixel clock
	.rstn(rst_n),           //reset signal high active
	.hs(video_hs),            //horizontal synchronization
	.vs(video_vs),            //vertical synchronization
	.ready(video_de),            //video valid
	.rgb_r(video_rgb[7:0]),         //video red data
	.rgb_g(video_rgb[15:8]),         //video green data
	.rgb_b(video_rgb[23:16])          //video blue data
);
//instantiate the HDMI driver
hdmi_transmitter hdmi_transmitter_inst(
    .pclk           (pixel_clk),
    .pclk_x5        (pixel_clk_5x),
    .rst_n        (rst_n),
                
    .video_din      (video_rgb),
    .video_hsync    (video_hs), 
    .video_vsync    (video_vs),
    .video_de       (video_de),
                
    .tmds_clk_p     (tmds_clk_p),
    .tmds_clk_n     (tmds_clk_n),
    .tmds_data_p    (tmds_data_p),
    .tmds_data_n    (tmds_data_n)
    );

endmodule 