//UDP Top module
module udp_top(
    input                rst_n       , //reset, active low
    //GMII
    input                gmii_rxc , //GMII receive data clock
    input                gmii_rxdv  , //GMII input data valid
    input        [7:0]   gmii_rxd    , //GMII input data
    input                gmii_txc , //GMII transmit data clock
    output               gmii_txen  , //GMII output data valid
    output       [7:0]   gmii_txd    , //GMII output data
    // udp port
    output               rxd_pkt_done, //a complete Ethernet packet has been received
    output               rxd_wr_en      , //receive data enable
    output       [31:0]  rxd_wr_data    , //received data
    output       [15:0]  rxd_wr_byte_num, //number of valid bytes received, unit: byte
    input                tx_start_en , //Ethernet transmit start
    input        [31:0]  tx_data     , //Ethernet data to send
    input        [15:0]  tx_byte_num , //number of valid bytes to send, unit: byte
    input        [47:0]  destination_mac     , //destination MAC address to send to
    input        [31:0]  destination_ip      , //destination IP address to send to
    output               tx_done     , //transmit done
    output               tx_request        //read data request
    );

//board mac address
parameter  MY_MAC = 48'h12_34_56_78_90_ab;     
//board ip 192.168.1.10
parameter  MY_IP  = {8'd192,8'd168,8'd1,8'd10};  
//destination mac ff_ff_ff_ff_ff_ff
parameter  DEST_MAC   = 48'hff_ff_ff_ff_ff_ff;    
//destination ip 192.168.1.100     
parameter  DEST_IP    = {8'd192,8'd168,8'd1,8'd5};  

//wire define
wire          crc_en  ; //CRC start CRC enable
wire          crc_clear ; //CRC CRC reset
wire  [7:0]   crc_d8  ; //8-bit input data to check

wire  [31:0]  crc_data; //CRC checksum data
wire  [31:0]  crc_next; //CRC next checksum result

assign  crc_d8 = gmii_txd;

// UDP RXD  module
udp_rxd 
   #(
    .MY_MAC(MY_MAC),         //parameter instantiation
    .MY_IP(MY_IP )
    )
   udp_rx_inst(
    .clk             (gmii_rxc ),        
    .rst_n           (rst_n       ),             
    .gmii_rxdv      (gmii_rxdv  ),                                 
    .gmii_rxd        (gmii_rxd    ),       
    .rxd_pkt_done    (rxd_pkt_done),      
    .rxd_wr_en          (rxd_wr_en      ),            
    .rxd_wr_data        (rxd_wr_data    ),          
    .rxd_wr_byte_num    (rxd_wr_byte_num)       
    );                                    

//Ethernet transmit module
udp_txd
   #(
    .MY_MAC     (MY_MAC), //
    .MY_IP      (MY_IP ),
    .DEST_MAC       (DEST_MAC),
    .DEST_IP        (DEST_IP)
    )
   udp_tx_inst(
    .clk             (gmii_txc),        
    .rst_n           (rst_n      ),             
    .tx_start_en     (tx_start_en),                   
    .tx_data         (tx_data    ),           
    .tx_byte_num     (tx_byte_num),    
    .destination_mac         (destination_mac    ),
    .destination_ip          (destination_ip     ),    
    .crc_data        (crc_data   ),          
    .crc_next        (crc_next[31:24]),
    .tx_done         (tx_done    ),           
    .tx_request          (tx_request     ),            
    .gmii_txen      (gmii_txen ),         
    .gmii_txd        (gmii_txd   ),       
    .crc_en          (crc_en     ),            
    .crc_clear         (crc_clear    )            
    );                                      

//ARP TXD module
crc32   crc32_inst(
    .clk             (gmii_txc),                      
    .rst_n           (rst_n      ),                          
    .data_in            (crc_d8     ),            
    .crc_en          (crc_en     ),                          
    .crc_clear         (crc_clear    ),                         
    .crc_data        (crc_data   ),                        
    .crc_next        (crc_next   )                         
    );

endmodule