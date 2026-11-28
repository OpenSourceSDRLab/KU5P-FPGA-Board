`timescale 1ns / 1ps

module serializer(
    input           rst_n,              // reset, active high
    input           paralell_clk,       // input parallel data clock
    input           serial_clk_5x,      // input serial data clock
    input   [9:0]   paralell_data,      // input parallel data

    output 	wire		data_p  ,   // output serial data
    output 	wire		data_n     // output serial data
    );
    
wire data_out;
wire [4:0] data_rise ={paralell_data[8],paralell_data[6],paralell_data[4],paralell_data[2],paralell_data[0]}; 
wire [4:0] data_fall ={paralell_data[9],paralell_data[7],paralell_data[5],paralell_data[3],paralell_data[1]};    
reg [4:0] data_rise_s =0;
reg [4:0] data_fall_s=0;
reg [2:0] cnt;  

always@(posedge serial_clk_5x or negedge rst_n)
begin
    if(!rst_n) begin
        cnt<=3'd0;
    end
    else begin
       cnt<=cnt[2]? 3'd0:cnt+3'd1;
       data_rise_s<=cnt[2]? data_rise :data_rise_s[4:1];
       data_fall_s<=cnt[2]? data_fall :data_fall_s[4:1];
    end
    
end 

   ODDRE1 #(
      .IS_C_INVERTED(1'b0),      // Optional inversion for C
      .IS_D1_INVERTED(1'b0),     // Unsupported, do not use
      .IS_D2_INVERTED(1'b0),     // Unsupported, do not use
      .SIM_DEVICE("ULTRASCALE"), // Set the device version (ULTRASCALE, ULTRASCALE_PLUS, ULTRASCALE_PLUS_ES1,
                                 // ULTRASCALE_PLUS_ES2, VERSAL, VERSAL_ES1, VERSAL_ES2)
      .SRVAL(1'b0)               // Initializes the ODDRE1 Flip-Flops to the specified value (1'b0, 1'b1)
   )
   ODDRE1_inst (
      .Q(data_out),   // 1-bit output: Data output to IOB
      .C(serial_clk_5x),   // 1-bit input: High-speed clock input
      .D1(data_rise_s[0]), // 1-bit input: Parallel data input 1
      .D2(data_fall_s[0]), // 1-bit input: Parallel data input 2
      .SR(~rst_n)  // 1-bit input: Active High Async Reset
   );
      OBUFDS OBUFDS_inst (
      .O(data_p),   // 1-bit output: Diff_p output (connect directly to top-level port)
      .OB(data_n), // 1-bit output: Diff_n output (connect directly to top-level port)
      .I(data_out)    // 1-bit input: Buffer input
   );
endmodule