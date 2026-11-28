//eth control module
module eth_ctrl(
    input              clk       ,    //system clock
    input              rst_n     ,    //system reset, active low
    //arp port                                 
    input              arp_rx_done,   //ARP receive done signal
    input              arp_rx_type,   //ARP receive type 0: request  1: reply
    output             arp_tx_en,     //ARP transmit enable
    output             arp_tx_type,   //ARP transmit type 0: request  1: reply
    input              arp_tx_done,   //ARP transmit done
    input              arp_gmii_txen,//ARP GMII output data valid
    input     [7:0]    arp_gmii_txd,  //ARP GMII output data
    //UDP  data input
    input              udp_gmii_txen,//UDP GMII output data valid
    input     [7:0]    udp_gmii_txd,  //UDP GMII output data
    //gmii tx data 
    output             gmii_txen,    //GMII output data valid
    output    [7:0]    gmii_txd       //UDP GMII output data
    );

//indicate whitch protocal
reg        protocol; //protocol switch signal

assign arp_tx_en = arp_rx_done && (arp_rx_type == 1'b0);
assign arp_tx_type = 1'b1;   //arp type fixed                               
assign gmii_txen = protocol ? udp_gmii_txen : arp_gmii_txen;
assign gmii_txd = protocol ? udp_gmii_txd : arp_gmii_txd;

//switch the GMII pins according to ARP transmit enable/done
always @(posedge clk or negedge rst_n) begin
    if(rst_n==1'b0)           protocol <= 1'b1;
    else if(arp_tx_en)   protocol <= 1'b0;
    else if(arp_tx_done) protocol <= 1'b1;
end

endmodule