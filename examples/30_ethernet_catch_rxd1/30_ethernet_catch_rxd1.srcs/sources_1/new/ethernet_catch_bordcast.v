module ethernet_catch_bordcast
    (
        input wire rst_n,
       input wire [3:0]gmii_rxd1,
       input wire gmii_rx_ctl1,
       input wire gmii_rx_clk1,
       output wire phy1_rstn
    );
    //plug a cable into Ethernet port 1 to capture the signals.
    //This example captures the receive signals of Ethernet port 1 by default
    
    assign phy1_rstn=1'b1;
    (*mark_debug="true"*) wire clk1;
    (*mark_debug="true"*)wire [7:0]rxd_eth1;
    
    
    assign clk1=gmii_rx_clk1;
   (*mark_debug="true"*)wire data_valid_posedge;
   (*mark_debug="true"*) wire data_valid_negedge;
    
    eth_catch eth_catch_inst1
    (
    .rstn(rst_n),
    .gmii_rxd(gmii_rxd1),
    .gmii_rx_dv(gmii_rx_ctl1),
    .gmii_rx_clk(gmii_rx_clk1),
    .eth_data_rxd(rxd_eth1),
    .eth_rxd_valid_ddr_posedge(data_valid_posedge),
    .eth_rxd_valid_ddr_negedge(data_valid_negedge)
    );
    
endmodule
