module single_to_diff
   (
    input wire clk,
    input wire rst_n,
    output wire [5:0]led,
    output wire [7:0]diff_out
    );
    /*********************************************************
    single-ended to differential output primitive
    this experiment uses the 1.8 V SSTL differential standard
    *********************************************************/
    parameter CLOCK_FREQ  =50000000;
    parameter COUNTER_MAX_CNT=CLOCK_FREQ-1;//change time 1s
    reg [31:0] cnt;
    reg   [5:0]led_state;
    
    assign led[0]=led_state[0];
    assign led[1]=led_state[1];
    assign led[2]=led_state[2];  
    assign led[3]=led_state[3];
    assign led[4]=led_state[4];
    assign led[5]=led_state[5];
    
    wire [3:0]cnt_bit_state;
    /**********************************
   count 1 s, then increment an 8-bit register led_state as a simple indication that the counter runs
    ************************************/
     always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            cnt <= 32'd0;
            led_state <= 'd0;
        end
        else begin
           if(cnt<COUNTER_MAX_CNT) cnt <= cnt + 1'b1;
           else begin//count 1 s
                cnt <= 32'd0;
                led_state <= led_state+'b1;
            end
        end
    end
    /**********************************
    single-ended to differential primitive (a primitive, not an IP core)
    primitives map directly to hardware; there are also differential-to-single-ended input, single-ended-to-differential output, etc.
    take the lowest 4 bits of cnt (the fastest toggling) and convert them to differential signals
    input I, outputs O and OB: O equals I and OB is its inverse. Signals after the primitive cannot be probed on chip and must go straight to external pins
    ************************************/    
    
    assign cnt_bit_state=cnt[3:0];
       OBUFDS #(
      .IOSTANDARD("DEFAULT"), // Specify the output I/O standard
      .SLEW("SLOW")           // Specify the output slew rate
   ) OBUFDS_inst1 (
      .O(diff_out[0]),     // Diff_p output (connect directly to top-level port)
      .OB(diff_out[1]),   // Diff_n output (connect directly to top-level port)
      .I(cnt_bit_state[0])      // Buffer input
   );
          OBUFDS #(
      .IOSTANDARD("DEFAULT"), // Specify the output I/O standard
      .SLEW("SLOW")           // Specify the output slew rate
   ) OBUFDS_inst2(
      .O(diff_out[2]),     // Diff_p output (connect directly to top-level port)
      .OB(diff_out[3]),   // Diff_n output (connect directly to top-level port)
      .I(cnt_bit_state[1])      // Buffer input
   );
          OBUFDS #(
      .IOSTANDARD("DEFAULT"), // Specify the output I/O standard
      .SLEW("SLOW")           // Specify the output slew rate
   ) OBUFDS_inst3 (
      .O(diff_out[4]),     // Diff_p output (connect directly to top-level port)
      .OB(diff_out[5]),   // Diff_n output (connect directly to top-level port)
      .I(cnt_bit_state[2])      // Buffer input
   );       OBUFDS #(
      .IOSTANDARD("DEFAULT"), // Specify the output I/O standard
      .SLEW("SLOW")           // Specify the output slew rate
   ) OBUFDS_inst4 (
      .O(diff_out[6]),     // Diff_p output (connect directly to top-level port)
      .OB(diff_out[7]),   // Diff_n output (connect directly to top-level port)
      .I(cnt_bit_state[3])      // Buffer input
   );
   
endmodule
