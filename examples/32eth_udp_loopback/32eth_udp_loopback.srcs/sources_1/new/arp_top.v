//arp module top
module arp_top(
    input                rst_n      , //reset, active low
    //GMII
    input                gmii_rxc, //GMII receive data clock
    input                gmii_rxdv , //GMII input data valid
    input        [7:0]   gmii_rxd   , //GMII input data
    input                gmii_txc, //GMII transmit data clock
    output               gmii_txen , //GMII output data valid
    output       [7:0]   gmii_txd   , //GMII output data
    //arp port
    output               arp_rx_done, //ARP receive done signal
    output               arp_rx_type, //ARP receive type 0: request  1: reply
    output       [47:0]  source_mac    , //received destination MAC address
    output       [31:0]  source_ip     , //received destination IP address
    input                arp_tx_en  , //ARP transmit enable
    input                arp_tx_type, //ARP transmit type 0: request  1: reply
    input        [47:0]  destination_mac    , //destination MAC address to send to
    input        [31:0]  desination_ip     , //destination IP address to send to
    output               tx_done      //transmit done
    );

//board mac 
parameter  MY_MAC = 48'h12_34_56_78_90_ab;     
//board ip 192.168.1.10
parameter  MY_IP  = {8'd192,8'd168,8'd1,8'd10};  
//destination mac ff_ff_ff_ff_ff_ff
parameter  DEST_MAC   = 48'hff_ff_ff_ff_ff_ff;    
//destination ip 192.168.1.100     
parameter  DEST_IP    = {8'd192,8'd168,8'd1,8'd5};  
//wire
wire           crc_en  ; //CRC start CRC enable
wire           crc_clear ; //CRC CRC reset
wire   [7:0]   crc_d8  ; //8-bit input data to check
wire   [31:0]  crc_data; //CRC checksum data
wire   [31:0]  crc_next; //CRC next checksum result

assign  crc_d8 = gmii_txd;

//ARP receive module
arp_rxd 
   #(
    .MY_MAC       (MY_MAC),         //parameter instantiation
    .MY_IP        (MY_IP )
    )
   arp_rxd_inst(
    .clk             (gmii_rxc),
    .rst_n           (rst_n),
    .gmii_rxdv      (gmii_rxdv),
    .gmii_rxd        (gmii_rxd  ),
    .arp_rx_done     (arp_rx_done),
    .arp_rx_type     (arp_rx_type),
    .source_mac         (source_mac    ),
    .source_ip       (source_ip     )
    );                                           

//ARP TXD module
arp_txd
   #(
    .MY_MAC     (MY_MAC), //
    .MY_IP      (MY_IP ),
    .DEST_MAC       (DEST_MAC),
    .DEST_IP        (DEST_IP)
    )
   arp_txd_inst(
    .clk             (gmii_txc),
    .rst_n           (rst_n),
    .arp_tx_en       (arp_tx_en ),
    .arp_tx_type     (arp_tx_type),
    .destination_mac         (destination_mac   ),
    .destination_ip          (desination_ip    ),
    .crc_data        (crc_data  ),
    .crc_next        (crc_next[31:24]),
    .tx_done         (tx_done   ),
    .gmii_txen      (gmii_txen),
    .gmii_txd        (gmii_txd  ),
    .crc_en          (crc_en    ),
    .crc_clear         (crc_clear   )
    );     

// data packet crc ,do crc32
crc32   crc32_inst(
    .clk             (gmii_txc),                      
    .rst_n           (rst_n      ),                          
    .data_in         (crc_d8     ),            
    .crc_en          (crc_en     ),                          
    .crc_clear         (crc_clear    ),                         
    .crc_data        (crc_data   ),                        
    .crc_next        (crc_next   )                         
    );

endmodule
