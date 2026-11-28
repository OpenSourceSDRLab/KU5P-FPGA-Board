
/***************************************
SD READ WRITE DEMO
press key to triger once read write
****************************************/
module sd_card_test(
            input           clk_in, //50Mhz
            input            rst_n,
            input            key,//triger once read write 
            output           sd_cs,//spi cs, DATA3 WIRE
            output           sd_clk,//spi clk CLK WIRE
            output           sd_mosi,//mosi CMD WIRE
            input            sd_miso,//miso DATA0 WIRE
            output [5:0]     led_state//indicate data increament
        );
//define state
parameter STATE_IDLE         = 'd0;
parameter STATE_READ         = 'd1;
parameter STATE_WRITE        = 'd2;
parameter STATE_DONE         = 'd3;

    (*mark_debug="true"*)reg[3:0] state_reg;
    (*mark_debug="true"*)wire             sd_init_done;
    (*mark_debug="true"*)reg              sd_card_read;
    (*mark_debug="true"*)wire[31:0]       sd_card_read_addr;
    (*mark_debug="true"*)wire[7:0]        sd_card_read_data;
    (*mark_debug="true"*)wire             sd_card_read_data_valid;
    (*mark_debug="true"*)wire             sd_card_read_end;
    (*mark_debug="true"*)reg              sd_card_write;
    (*mark_debug="true"*)wire[31:0]       sd_card_write_addr;
    (*mark_debug="true"*)reg [7:0]        sd_card_write_data;
    (*mark_debug="true"*)wire             sd_card_write_data_req;
    (*mark_debug="true"*)wire             sd_card_write_end;
    (*mark_debug="true"*)reg[9:0]         wr_cnt;
    (*mark_debug="true"*)reg[9:0]         rd_cnt;
    (*mark_debug="true"*)wire             key_triger;
    (*mark_debug="true"*)reg[7:0]         read_data;

//operation sd addr start
assign  sd_card_read_addr = 32'd0;
assign  sd_card_write_addr = 32'd0;

assign  led_state = read_data[5:0];

wire        sys_clk;
   BUFG BUFG_inst (
      .O(sys_clk), // 1-bit output: Clock output
      .I(clk_in)  // 1-bit input: Clock input
   );

// if key press down,will triger onece read write
reg triger_start_reg;
reg key_pre_value_reg;
reg key_now_value_reg;
assign key_triger=triger_start_reg;
always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)begin
	   key_pre_value_reg<='b1;
	   key_now_value_reg<='b1;
	   triger_start_reg<='b0;
	end
	else begin
	   key_pre_value_reg<=key_now_value_reg;
	   key_now_value_reg=key;
	   if((key_pre_value_reg=='b1)&&(key_now_value_reg=='b0))triger_start_reg<='b1;//negedge detect
	   else triger_start_reg<='b0;
	end
end

always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
		wr_cnt <= 10'd0;
	else if(state_reg == STATE_WRITE)
	begin
		if(sd_card_write_data_req == 1'b1)
			wr_cnt <= wr_cnt + 10'd1;
	end
	else
		wr_cnt <= 10'd0;
end

always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
		rd_cnt <= 10'd0;
	else if(state_reg == STATE_READ)
	begin
		if(sd_card_read_data_valid == 1'b1)
			rd_cnt <= rd_cnt + 10'd1;
	end
	else
		rd_cnt <= 10'd0;
end

always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
		read_data <= 8'd0;
	else if(state_reg == STATE_READ)
	begin
		if(sd_card_read_data_valid == 1'b1 && rd_cnt == 10'd0)
			read_data <= sd_card_read_data;
	end
	else if(state_reg == STATE_DONE && key_triger == 1'b1)
		read_data <= read_data + 8'd1;
end

always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
		sd_card_write_data <= 8'd0;
	else if(sd_card_write_data_req)
		sd_card_write_data <= read_data + wr_cnt[7:0];
end

always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
	begin
		state_reg <= STATE_IDLE;
		sd_card_read <= 1'b0;
		sd_card_write <= 1'b0;
	end
	else if(sd_init_done == 1'b0)
	begin
		state_reg <= STATE_IDLE;
	end
	else
		case(state_reg)
			STATE_IDLE:begin
				state_reg <= STATE_READ;
			end
			STATE_WRITE:begin
				if(sd_card_write_end == 1'b1)
				begin
					sd_card_write <= 1'b0;
					state_reg <= STATE_READ;
				end
				else
					sd_card_write <= 1'b1;
			end
			
			STATE_READ:begin
				if(sd_card_read_end == 1'b1)
				begin
					state_reg <= STATE_DONE;
					sd_card_read <= 1'b0;
				end
				else
				begin
					sd_card_read <= 1'b1;
				end                 
			end         
			STATE_DONE:begin
				if(key_triger == 1'b1)
					state_reg <= STATE_WRITE;
			end
			default:
				state_reg <= STATE_IDLE;
		endcase
end

sd_card_top  sd_card_top_m0(
	.clk                        (sys_clk ),
	.rst                        (~rst_n),
	.sd_cs                      (sd_cs),
	.sd_clk                     (sd_clk),
	.sd_mosi                    (sd_mosi),
	.sd_miso                    (sd_miso),
	.sd_init_done               (sd_init_done),
	.sd_card_read               (sd_card_read),
	.sd_card_read_addr          (sd_card_read_addr),
	.sd_card_read_data          (sd_card_read_data),
	.sd_card_read_data_valid    (sd_card_read_data_valid),
	.sd_card_read_end           (sd_card_read_end),
	.sd_card_write              (sd_card_write),
	.sd_card_write_addr         (sd_card_write_addr),
	.sd_card_write_data         (sd_card_write_data),
	.sd_card_write_data_req     (sd_card_write_data_req),
	.sd_card_write_end          (sd_card_write_end)
);

endmodule 