//tx_data  and tx ctrl generation
module gtwizard_ultrascale_0_example_stimulus_8b10b (
  input  wire         gtwiz_reset_all_in,
  input  wire         gtwiz_userclk_tx_usrclk2_in,
  input  wire         gtwiz_userclk_tx_active_in,
  output wire  [15:0] txctrl0_out,
  output wire  [15:0] txctrl1_out,
  (*mark_debug="true"*)output wire   [7:0] txctrl2_out,
  (*mark_debug="true"*)output wire [31:0] txdata_out
);

  wire   [31:0] txdata_prbs;
  wire   [31:0] txdata_char = {4{8'hBC}};//key char
  reg    [31:0] txdata_reg  = 32'b0;
  reg    [7:0]  txctrl2_reg = 8'b0;
  assign        txctrl0_out = 16'b0;
  assign        txctrl1_out = 16'b0;
  assign        txctrl2_out = txctrl2_reg;
  assign        txdata_out  = txdata_reg;

 //state machine
    parameter TX_STATE_IDLE=4'd0;
    parameter TX_STATE_SYNC1=4'd1;
    parameter TX_STATE_SYNC2=4'd2;
    parameter TX_STATE_WAIT=4'd3;
    parameter TX_STATE_HEAD1=4'd4;  
    parameter TX_STATE_HEAD2=4'd5; 
    parameter TX_STATE_HEAD3=4'd6;   
    parameter TX_STATE_PAYLOAD=4'd7;
    
    parameter TX_IDLE_TIMEOUT='d2;
    parameter TX_SYNC_TIMEOUT='d2;
    parameter TX_SEND_TIMEOUT='d512;    
    
    reg [9:0]counter_timeout_reg;
    (*mark_debug="true"*)reg[3:0]tx_state_reg;
  always @(posedge gtwiz_userclk_tx_usrclk2_in) begin
   if(gtwiz_reset_all_in==1'b1)begin
       tx_state_reg<=TX_STATE_IDLE;
       counter_timeout_reg<='d0;
   end
   else begin
       case(tx_state_reg)
           TX_STATE_IDLE:begin//idledo nothing
               if(counter_timeout_reg<TX_IDLE_TIMEOUT)counter_timeout_reg<=counter_timeout_reg+'d1;
               else begin
                   counter_timeout_reg<='d0;
                   tx_state_reg<=TX_STATE_SYNC1;
               end
           end
           TX_STATE_SYNC1:begin//send keychar and sync data1
               if(counter_timeout_reg<TX_SYNC_TIMEOUT)counter_timeout_reg<=counter_timeout_reg+'d1;
               else begin
                   counter_timeout_reg<='d0;
                   tx_state_reg<=TX_STATE_SYNC2;
               end
           end
           TX_STATE_SYNC2:begin//send keychar and sync data2
               if(counter_timeout_reg<TX_SYNC_TIMEOUT)counter_timeout_reg<=counter_timeout_reg+'d1;
               else begin
                   counter_timeout_reg<='d0;
                   tx_state_reg<=TX_STATE_WAIT;
               end
           end       
           TX_STATE_WAIT:begin//user data header0
               tx_state_reg<=TX_STATE_HEAD1;
           end
           TX_STATE_HEAD1:begin//user data header1
               tx_state_reg<=TX_STATE_HEAD2;
           end
           TX_STATE_HEAD2:begin//user data header2
               tx_state_reg<=TX_STATE_HEAD3;
           end 
            TX_STATE_HEAD3:begin////user data payload
               tx_state_reg<=TX_STATE_PAYLOAD;
           end                
           TX_STATE_PAYLOAD:begin
               if(counter_timeout_reg<TX_SEND_TIMEOUT)counter_timeout_reg<=counter_timeout_reg+'d1;
               else begin
                   counter_timeout_reg<='d0;
                   tx_state_reg<=TX_STATE_IDLE;//go back to idle
               end   
           end
       endcase
   end
  end

  reg [31:0]test_increament_data_reg;
  always @(posedge gtwiz_userclk_tx_usrclk2_in) begin
       if(gtwiz_reset_all_in==1'b1)begin
           txctrl2_reg<=8'b0000_0000;
           txdata_reg<=32'd0;
           test_increament_data_reg<='d0;
       end
       else begin
       case(tx_state_reg)
           TX_STATE_IDLE:begin//send nothing
                txctrl2_reg<=8'h01;
                txdata_reg<=32'h000000bc;
           end
           TX_STATE_SYNC1:begin
                txctrl2_reg<=8'h01;
                txdata_reg<=32'h55aa55bc; //sync1 data=32'h55aa55bc      
           end           
           TX_STATE_SYNC2:begin
                txctrl2_reg<=8'h01;
                txdata_reg<=32'h5a5a5abc; //sync2 data=32'h5a5a5abc            
           end
        TX_STATE_WAIT:begin
            txctrl2_reg<=8'h00;
            txdata_reg<='h00000000;//do nothing,data=0,no use
        end
       TX_STATE_HEAD1:begin
          txdata_reg<='h55aa55aa;//user data frame header0
       end
       TX_STATE_HEAD2:begin
           txdata_reg<='h5a5a5a5a;//user data frame header1
       end 
       TX_STATE_HEAD3:begin
           txdata_reg<='ha5a5a5a5; //user data frame header2       
       end                      
       TX_STATE_PAYLOAD:begin
            test_increament_data_reg<=test_increament_data_reg+'d1;    
            txdata_reg<=test_increament_data_reg;//send data just increament
       end
       endcase
     end
   end
  
endmodule
