module ddr4_read_write
       (
        input                   sys_rstn, //Common port for all controllers
		output                  c0_init_calib_complete,
		input                   c0_sys_clk_p,
		input                   c0_sys_clk_n,
		output                  c0_ddr4_act_n,
		output [16:0]           c0_ddr4_adr,
		output [1:0]            c0_ddr4_ba,
		output [0:0]            c0_ddr4_bg,
		output [0:0]            c0_ddr4_cke,
		output [0:0]            c0_ddr4_odt,
		output [0:0]            c0_ddr4_cs_n,
		output [0:0]            c0_ddr4_ck_t,
		output [0:0]            c0_ddr4_ck_c,
		output                  c0_ddr4_reset_n,
		inout  [3:0]            c0_ddr4_dm_dbi_n,
		inout  [31:0]           c0_ddr4_dq,
		inout  [3:0]            c0_ddr4_dqs_t,
		inout  [3:0]            c0_ddr4_dqs_c
        );
		
    wire ui_clk;
    wire ui_rst;
    wire peripheral_aresetn;
    assign ui_rst=~peripheral_aresetn;

wire [31:0]S00_AXI_RD_araddr;
wire [1:0]S00_AXI_RD_arburst;
wire [3:0]S00_AXI_RD_arcache;
wire [5:0]S00_AXI_RD_arid;
wire [7:0]S00_AXI_RD_arlen;
wire [1:0]S00_AXI_RD_arlock;
wire [2:0]S00_AXI_RD_arprot;
wire [3:0]S00_AXI_RD_arqos;
wire S00_AXI_RD_arready;
wire [2:0]S00_AXI_RD_arsize;
wire S00_AXI_RD_arvalid;
wire [31:0]S00_AXI_RD_awaddr;
wire [1:0]S00_AXI_RD_awburst;
wire [3:0]S00_AXI_RD_awcache;
wire [5:0]S00_AXI_RD_awid;
wire [3:0]S00_AXI_RD_awlen;
wire [1:0]S00_AXI_RD_awlock;
wire [2:0]S00_AXI_RD_awprot;
wire [3:0]S00_AXI_RD_awqos;
wire S00_AXI_RD_awready;
wire [2:0]S00_AXI_RD_awsize;
wire S00_AXI_RD_awvalid;
wire [5:0]S00_AXI_RD_bid;
wire S00_AXI_RD_bready;
wire [1:0]S00_AXI_RD_bresp;
wire S00_AXI_RD_bvalid;
wire [127:0]S00_AXI_RD_rdata;
wire [5:0]S00_AXI_RD_rid;
wire S00_AXI_RD_rlast;
wire S00_AXI_RD_rready;
wire [1:0]S00_AXI_RD_rresp;
wire S00_AXI_RD_rvalid;
wire [127:0]S00_AXI_RD_wdata;
wire [5:0]S00_AXI_RD_wid;
wire S00_AXI_RD_wlast;
wire S00_AXI_RD_wready;
wire [7:0]S00_AXI_RD_wstrb;
wire S00_AXI_RD_wvalid;

wire [31:0]S00_AXI_WR_awaddr;
wire [1:0]S00_AXI_WR_awburst;
wire [3:0]S00_AXI_WR_awcache;
wire [5:0]S00_AXI_WR_awid;
wire [7:0]S00_AXI_WR_awlen;
wire [0:0]S00_AXI_WR_awlock;
wire [2:0]S00_AXI_WR_awprot;
wire [3:0]S00_AXI_WR_awqos;
wire S00_AXI_WR_awready;
wire [3:0]S00_AXI_WR_awregion;
wire [2:0]S00_AXI_WR_awsize;
wire S00_AXI_WR_awvalid;
wire [5:0]S00_AXI_WR_bid;
wire S00_AXI_WR_bready;
wire [1:0]S00_AXI_WR_bresp;
wire S00_AXI_WR_bvalid;
wire [127:0]S00_AXI_WR_wdata;
wire S00_AXI_WR_wlast;
wire S00_AXI_WR_wready;
wire [15:0]S00_AXI_WR_wstrb;
wire S00_AXI_WR_wvalid;
wire axi_hp_clk;

parameter ADDR_INCREAMENT  ='d2048;
parameter DATA_WRITE_INCREAMENT='h0101_0101_0101_0101_0101_0101_0101_0101;
parameter WRITE_ADDR_OFFSET=0;
parameter READ_ADDR_OFFSET=0;
parameter ADDR_MAX=WRITE_ADDR_OFFSET+1024*1024*128;
parameter TRIGER_CNT=512-1;
parameter WRITE_CNT=200-1;
parameter READ_CNT=200-1;
parameter WAIT_CNT=3;
reg [31:0]triger_write_cnt_reg;
//trigger a write every 512 clock cycles, when the counter is 0
always@(posedge ui_clk or posedge ui_rst)
begin
    if(ui_rst==1'b1)begin
        triger_write_cnt_reg<='b0;
    end
    else begin
        if(triger_write_cnt_reg<TRIGER_CNT)triger_write_cnt_reg<=triger_write_cnt_reg+'d1;
        else triger_write_cnt_reg<='b0;
    end
end
//simple write address increment: the data counts up while read enable is 1

(*mark_debug="true"*)wire write_req;
(*mark_debug="true"*)wire read_req;
(*mark_debug="true"*)wire read_data_valid;
(*mark_debug="true"*)reg [127:0]write_data_reg;
(*mark_debug="true"*)wire [127:0]read_data;
(*mark_debug="true"*)reg [31:0]addr_req_reg;
(*mark_debug="true"*)wire wr_burst_finish;
(*mark_debug="true"*)wire rd_burst_finish;
(*mark_debug="true"*)wire wr_data_input_en;


(*mark_debug="true"*)reg [2:0] state_reg;
parameter STATE_IDLE='d0;
parameter STATE_TRIGER_WR='d1;
parameter STATE_WRITE='d2;
parameter STATE_WAIT='d3;
parameter STATE_TRIGER_RD='d4;
parameter STATE_READ='d5;
reg [8:0]counter_timeout_reg;

assign write_req=(state_reg==STATE_TRIGER_WR)?1'b1:1'b0;
assign read_req=(state_reg==STATE_TRIGER_RD)?1'b1:1'b0;
assign wr_burst_addr=addr_req_reg;
assign rd_burst_addr=addr_req_reg;

//write read 
always@(posedge ui_clk or posedge ui_rst)
begin
    if(ui_rst==1'b1)begin
        state_reg<=STATE_IDLE;
        counter_timeout_reg<='d0;
    end
    else begin
    case(state_reg)
        STATE_IDLE:begin
                if(triger_write_cnt_reg==TRIGER_CNT)state_reg<=STATE_TRIGER_WR;
            end
        STATE_TRIGER_WR:begin
            state_reg<=STATE_WRITE;
            end    
        STATE_WRITE:begin
            if(counter_timeout_reg<WRITE_CNT)counter_timeout_reg<=counter_timeout_reg+'d1;
            else begin
                counter_timeout_reg<='d0;            
                state_reg<=STATE_WAIT;
            end
            end
        STATE_WAIT:begin
            if(counter_timeout_reg<WAIT_CNT)counter_timeout_reg<=counter_timeout_reg+'d1;
            else begin
                counter_timeout_reg<='d0;            
                state_reg<=STATE_TRIGER_RD;
            end            
            end            
        STATE_TRIGER_RD:begin
            state_reg<=STATE_READ;
            end
        STATE_READ:begin
            if(counter_timeout_reg<READ_CNT)counter_timeout_reg<=counter_timeout_reg+'d1;
            else begin
                counter_timeout_reg<='d0;            
                state_reg<=STATE_IDLE;
            end
            end                    
    endcase
    end
end

reg [7:0]read_len_reg;
reg [7:0]write_len_reg;

//addr increament,data increament
always@(posedge ui_clk or posedge ui_rst)
begin
    if(ui_rst==1'b1)begin
        read_len_reg<='d128;
        write_len_reg<='d128;
        addr_req_reg<='d0;
        write_data_reg<='d0;
    end
    else begin
        if(rd_burst_finish=='b1)addr_req_reg<=addr_req_reg+ADDR_INCREAMENT;
        if((state_reg==STATE_WRITE))begin
            if(wr_data_input_en==1'b1)write_data_reg<=write_data_reg+DATA_WRITE_INCREAMENT;
        end
        else if(state_reg==STATE_IDLE)write_data_reg<='d0;
    end
end

  axi_master_write axi_master_write_inst
    (
      .ARESETN(~ui_rst),
      .ACLK(ui_clk),
      .M_AXI_AWID(S00_AXI_WR_awid),
      .M_AXI_AWADDR(S00_AXI_WR_awaddr), 
      .M_AXI_AWLEN(S00_AXI_WR_awlen),
      .M_AXI_AWSIZE(S00_AXI_WR_awsize),
      .M_AXI_AWBURST(S00_AXI_WR_awburst),
      .M_AXI_AWLOCK(S00_AXI_WR_awlock),
      .M_AXI_AWCACHE(S00_AXI_WR_awcache),
      .M_AXI_AWPROT(S00_AXI_WR_awprot),
      .M_AXI_AWQOS(S00_AXI_WR_awqos),
      .M_AXI_AWUSER(),
      .M_AXI_AWVALID(S00_AXI_WR_awvalid),
      .M_AXI_AWREADY(S00_AXI_WR_awready),
     
      .M_AXI_WDATA(S00_AXI_WR_wdata),
      .M_AXI_WSTRB(S00_AXI_WR_wstrb),
      .M_AXI_WLAST(S00_AXI_WR_wlast),
      .M_AXI_WUSER(),
      .M_AXI_WVALID(S00_AXI_WR_wvalid),
      .M_AXI_WREADY(S00_AXI_WR_wready),
      .M_AXI_BID(S00_AXI_WR_bid),
      .M_AXI_BRESP(S00_AXI_WR_bresp),
      .M_AXI_BUSER(),
      .M_AXI_BVALID(S00_AXI_WR_bvalid),
      .M_AXI_BREADY(S00_AXI_WR_bready),
      
      .WR_START(write_req),
      .WR_ADRS(wr_burst_addr),
      .WR_LEN(write_len_reg), 
      .WR_READY(),
      .WR_FIFO_RE(wr_data_input_en),
      .WR_FIFO_EMPTY(1'b0),
      .WR_FIFO_AEMPTY(1'b0),
      .WR_FIFO_DATA(write_data_reg),
	  .WR_DONE(wr_burst_finish)                       
    );
    axi_master_read axi_master_read_inst
    (
      . ARESETN(~ui_rst),
      . ACLK(ui_clk),
      . M_AXI_ARID(S00_AXI_RD_arid),
      . M_AXI_ARADDR(S00_AXI_RD_araddr),
      . M_AXI_ARLEN(S00_AXI_RD_arlen),
      . M_AXI_ARSIZE(S00_AXI_RD_arsize),
      . M_AXI_ARBURST(S00_AXI_RD_arburst),
      . M_AXI_ARLOCK(S00_AXI_RD_arlock),
      . M_AXI_ARCACHE(S00_AXI_RD_arcache),
      . M_AXI_ARPROT(S00_AXI_RD_arprot),
      . M_AXI_ARQOS(S00_AXI_RD_arqos),
      . M_AXI_ARUSER(),
      . M_AXI_ARVALID(S00_AXI_RD_arvalid),
      . M_AXI_ARREADY(S00_AXI_RD_arready),
      . M_AXI_RID(S00_AXI_RD_rid),
      . M_AXI_RDATA(S00_AXI_RD_rdata),
      . M_AXI_RRESP(S00_AXI_RD_rresp),
      . M_AXI_RLAST(S00_AXI_RD_rlast),
      . M_AXI_RUSER(),
      . M_AXI_RVALID(S00_AXI_RD_rvalid),
      . M_AXI_RREADY(S00_AXI_RD_rready),

      . RD_START(read_req),
      . RD_ADRS(rd_burst_addr),
      . RD_LEN(read_len_reg), 
      . RD_READY(),
      . RD_FIFO_WE(read_data_valid),
      . RD_FIFO_DATA(read_data),
      . RD_DONE(rd_burst_finish)
    );

design_1_wrapper design_1_wrapper_inst
   (
	.C0_DDR4_act_n(c0_ddr4_act_n),
	.C0_DDR4_adr(c0_ddr4_adr),
	.C0_DDR4_ba(c0_ddr4_ba),
	.C0_DDR4_bg(c0_ddr4_bg),
	.C0_DDR4_ck_c(c0_ddr4_ck_c),
	.C0_DDR4_ck_t(c0_ddr4_ck_t),
	.C0_DDR4_cke(c0_ddr4_cke),
	.C0_DDR4_cs_n(c0_ddr4_cs_n),
	.C0_DDR4_dm_n(c0_ddr4_dm_dbi_n),
	.C0_DDR4_dq(c0_ddr4_dq),
	.C0_DDR4_dqs_c(c0_ddr4_dqs_c),
	.C0_DDR4_dqs_t(c0_ddr4_dqs_t),
	.C0_DDR4_odt(c0_ddr4_odt),
	.C0_DDR4_reset_n(c0_ddr4_reset_n),
	.C0_SYS_CLK_clk_n(c0_sys_clk_n),
	.C0_SYS_CLK_clk_p(c0_sys_clk_p),
	
	.S00_AXI_araddr(S00_AXI_RD_araddr),
	.S00_AXI_arburst(S00_AXI_RD_arburst),
	.S00_AXI_arcache(S00_AXI_RD_arcache),
	.S00_AXI_arid(S00_AXI_RD_arid),
	.S00_AXI_arlen(S00_AXI_RD_arlen),
	.S00_AXI_arlock(S00_AXI_RD_arlock),
	.S00_AXI_arprot(S00_AXI_RD_arprot),
	.S00_AXI_arqos(S00_AXI_RD_arqos),
	.S00_AXI_arready(S00_AXI_RD_arready),
	.S00_AXI_arsize(S00_AXI_RD_arsize),
	.S00_AXI_arvalid(S00_AXI_RD_arvalid),
	
	.S00_AXI_awaddr(S00_AXI_WR_awaddr),
	.S00_AXI_awburst(S00_AXI_WR_awburst),
	.S00_AXI_awcache(S00_AXI_WR_awcache),
	.S00_AXI_awid(S00_AXI_WR_awid),
	.S00_AXI_awlen(S00_AXI_WR_awlen),
	.S00_AXI_awlock(S00_AXI_WR_awlock),
	.S00_AXI_awprot(S00_AXI_WR_awprot),
	.S00_AXI_awqos(S00_AXI_WR_awqos),
	.S00_AXI_awready(S00_AXI_WR_awready),
	.S00_AXI_awsize(S00_AXI_WR_awsize),
	.S00_AXI_awvalid(S00_AXI_WR_awvalid),
	
	.S00_AXI_bid(S00_AXI_WR_bid),
	.S00_AXI_bready(S00_AXI_WR_bready),
	.S00_AXI_bresp(S00_AXI_WR_bresp),
	.S00_AXI_bvalid(S00_AXI_WR_bvalid),
	.S00_AXI_rdata(S00_AXI_RD_rdata),
	.S00_AXI_rid(S00_AXI_RD_rid),
	.S00_AXI_rlast(S00_AXI_RD_rlast),
	.S00_AXI_rready(S00_AXI_RD_rready),
	.S00_AXI_rresp(S00_AXI_RD_rresp),
	.S00_AXI_rvalid(S00_AXI_RD_rvalid),
	.S00_AXI_wdata(S00_AXI_WR_wdata),
	.S00_AXI_wlast(S00_AXI_WR_wlast),
	.S00_AXI_wready(S00_AXI_WR_wready),
	.S00_AXI_wstrb(S00_AXI_WR_wstrb),
	.S00_AXI_wvalid(S00_AXI_WR_wvalid),
	
	.ddr4_rst(~sys_rstn),
	.ddr4_ui_clk(ui_clk),
	.init_calib_complete(c0_init_calib_complete),
	.peripheral_aresetn(peripheral_aresetn)
	);

endmodule
