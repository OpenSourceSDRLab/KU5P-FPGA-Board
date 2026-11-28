//data rx parase
module gtwizard_ultrascale_0_example_checking_8b10b (
  input  wire         gtwiz_reset_all_in,
  input  wire         gtwiz_userclk_rx_usrclk2_in,
  input  wire         gtwiz_userclk_rx_active_in,
  (*mark_debug="true"*)input  wire  [15:0] rxctrl0_in,
  input  wire  [15:0] rxctrl1_in,
  input  wire   [7:0] rxctrl2_in,
  input  wire   [7:0] rxctrl3_in,
  (*mark_debug="true"*)input  wire [31:0] rxdata_in,
  output reg          prbs_match_out = 1'b0
);

  reg [31:0]rx_tmp_reg1;
  reg [31:0]rx_tmp_reg2;
  
  (*mark_debug="true"*)reg [31:0]rx_data_out;//this data is final output
  (*mark_debug="true"*)reg [2:0]rx_byte_switch_reg;
  (*mark_debug="true"*)wire sync_start_flag;
  assign sync_start_flag=(rxctrl0_in[3:0]==4'b0000)?1'b0:1'b1;
  
  //parase data shift
  always @(posedge gtwiz_userclk_rx_usrclk2_in) begin
      if(gtwiz_reset_all_in==1'b1)begin
          rx_byte_switch_reg<=3'd0;
      end
      else begin
          if((rxctrl0_in[3:0]==4'b0001)&&(rxdata_in[7:0]==8'hbc))begin
              rx_byte_switch_reg<=3'd0;
          end
          else if((rxctrl0_in[3:0]==4'b0010)&&(rxdata_in[15:8]==8'hbc))begin
              rx_byte_switch_reg<=3'd1;
          end
          else if((rxctrl0_in[3:0]==4'b0100)&&(rxdata_in[23:16]==8'hbc))begin
              rx_byte_switch_reg<=3'd2;
          end
          else if((rxctrl0_in[3:0]==4'b1000)&&(rxdata_in[31:24]==8'hbc))begin
              rx_byte_switch_reg<=3'd3;
          end
      end
  end
  //get data after shift
  always @(posedge gtwiz_userclk_rx_usrclk2_in) begin
      if(gtwiz_reset_all_in==1'b1)begin
          rx_tmp_reg1<='d0;
          rx_tmp_reg2<='d0;
      end
      else begin
        case(rx_byte_switch_reg)
            3'd0:rx_tmp_reg1[31:0]<=rxdata_in[31:0];
            3'd1:rx_tmp_reg1[31:0]<={rxdata_in[23:0],rxdata_in[31:24]};
            3'd2:rx_tmp_reg1[31:0]<={rxdata_in[15:0],rxdata_in[31:16]};
            3'd3:rx_tmp_reg1[31:0]<={rxdata_in[7:0],rxdata_in[31:8]};
            endcase
            rx_tmp_reg2<=rx_tmp_reg1;
      end
  end  
  
  //if data delay one clk period half word,reposition
  (*mark_debug="true"*)reg ex_position_reg;
  always @(posedge gtwiz_userclk_rx_usrclk2_in) begin
      if(gtwiz_reset_all_in==1'b1)begin
          ex_position_reg<='b0;
          rx_data_out<='d0;
      end
      else begin
          if((sync_start_flag==1)&&(rx_tmp_reg1==32'h55aa55bc))ex_position_reg<=1'b0;
          else if((sync_start_flag==1)&&(rx_tmp_reg1==32'h55aa5abc))ex_position_reg<=1'b1;
          case(ex_position_reg)
              1'b0:rx_data_out<= rx_tmp_reg1; 
              1'b1:rx_data_out<={rx_tmp_reg1[31:16],rx_tmp_reg2[15:0]};
          endcase
      end
  end 
endmodule
