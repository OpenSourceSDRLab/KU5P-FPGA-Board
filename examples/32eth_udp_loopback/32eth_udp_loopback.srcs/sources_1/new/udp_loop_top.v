//ETH UDP LOOPBACK
module udp_loop_top
(
    input              clk   , //system clk ,50Mhz
    input              rst_n , //system resetn
    //RGMII
    input              phy_rxc   , //rxclk
    input              phy_rx_ctrl, //rx ctrl
    input       [3:0]  phy_rxd   , //rxd[3:0]
    output             phy_txc   , //txclk
    output             phy_tx_ctrl, //
    output      [3:0]  phy_txd   , //txd[3:0]         
    output             phy_rstn,   //phy rst,active low
    
    output      [1:0]  linkspeed,
    output             mdc  , //MDIO CLK
    inout              mdio  //MDIO DATA 
    );
    
//board mac 
parameter  MY_MAC = 48'h12_34_56_78_90_ab;     
//board ip 192.168.1.10
parameter  MY_IP  = {8'd192,8'd168,8'd1,8'd10};  
//destination mac ff_ff_ff_ff_ff_ff
parameter  DEST_MAC   = 48'hff_ff_ff_ff_ff_ff;    
//destination ip 192.168.1.100     
parameter  DEST_IP    = {8'd192,8'd168,8'd1,8'd5};  

//wire define
wire          mdio_clk;
wire          clk_200m   ; //clock for IO delay
              
(*mark_debug="true"*)wire          gmii_rxc; //GMII receive clock
(*mark_debug="true"*)wire          gmii_rxdv ; //GMII receive data valid
(*mark_debug="true"*)wire  [7:0]   gmii_rxd   ; //GMII receive data
(*mark_debug="true"*)wire          gmii_txc; //GMII transmit clock
(*mark_debug="true"*)wire          gmii_txen ; //GMII transmit data enable
(*mark_debug="true"*)wire  [7:0]   gmii_txd   ; //GMII send data

(*mark_debug="true"*)wire          arp_gmii_txen; //ARP GMII output data valid
(*mark_debug="true"*)wire  [7:0]   arp_gmii_txd  ; //ARP GMII output data
(*mark_debug="true"*)wire          arp_rx_done   ; //ARP receive done signal
(*mark_debug="true"*)wire          arp_rx_type   ; //ARP receive type 0: request  1: reply
wire  [47:0]  source_mac       ; //source MAC address
wire  [31:0]  source_ip        ; //source IP address
(*mark_debug="true"*)wire          arp_tx_en     ; //ARP transmit enable
wire          arp_tx_type   ; //ARP transmit type 0: request  1: reply
wire  [47:0]  destination_mac       ; //destination MAC address
wire  [31:0]  desination_ip        ; //destination IP address
(*mark_debug="true"*)wire          arp_tx_done   ; //ARP done flag

wire          udp_gmii_txen; //UDP GMII data transmit enable
wire  [7:0]   udp_gmii_txd  ; //UDP GMII send data
wire          rxd_pkt_done  ; //UDP packet received
wire          rxd_wr_en        ; //UDP receive data enable
wire  [31:0]  rxd_wr_data      ; //UDP receive data
wire  [15:0]  rxd_wr_byte_num  ; //UDP number of valid bytes received, unit: byte
wire  [15:0]  tx_byte_num   ; //UDP number of valid bytes to send, unit: byte
wire          udp_tx_done   ; //UDP transmit done
wire          tx_request        ; //UDP read data request
wire  [31:0]  tx_data       ; //UDP data to send


assign phy_rstn = rst_n;


assign tx_start_en = rxd_pkt_done;
assign tx_byte_num = rxd_wr_byte_num;
assign destination_mac = source_mac;
assign desination_ip = source_ip;


// clock , output 200M to iodelay, 50 MHz to the MDIO module clock
clk_wiz clk_wiz_inst
(
    .clk_in1   (clk   ),//input 50Mhz
    .clk_out1  (),  
    .clk_out2  (mdio_clk),//output 50Mhz
    .resetn     (rst_n)
);

wire          mdio_triger    ;  //triger satrt
wire          write_read   ;  //0 is write,1 is read
wire  [4:0]   phy_reg_addr    ;  //phy reg addr
wire  [15:0]  write_data ;  //write data
wire          done    ;  //read/write done
wire  [15:0]  read_data ;  //readout data
wire          read_ack  ;  //read ack
wire          mdio_divid_clk    ;  //mdio clk

mdio_driver mdio_driver_inst1(
    .clk        (mdio_clk),
    .rst_n      (rst_n),
    .mdio_triger    (mdio_triger),
    .write_read   (write_read  ),   
    .reg_addr    (phy_reg_addr   ),   
    .write_data (write_data),   
    .done    (done),   
    .read_data (read_data),   
    .read_ack  (read_ack ),   
    .divid_clk  (mdio_divid_clk),    
    .phy_mdc    (mdc),   
    .phy_mdio   (mdio)   
);      

//MDIO READ WRITE CONTROL  
mdio_read_write  mdio_read_write_inst1(
    .clk           (mdio_divid_clk),  
    .rst_n         (rst_n ),  
    .rst_trig      (1'b1 ),  
    .done          (done   ),  
    .read_data     (read_data),  
    .read_ack      (read_ack ),  
    .mdio_triger   (mdio_triger   ),  
    .write_read    (write_read  ),  
    .reg_addr      (phy_reg_addr   ),  
    .write_data    (write_data),  
    .state_led     (linkspeed)
);      

//RGMII to GMII,4BIT DDR to 8BIT SDR
gmii_to_rgmii  gmii_to_rgmii_inst(
    .gmii_rxc      (gmii_rxc ),
    .gmii_rxdv    (gmii_rxdv),
    .gmii_rxd      (gmii_rxd),
    .gmii_txc      (gmii_txc),
    .gmii_txen    (gmii_txen),
    .gmii_txd      (gmii_txd),
    .rgmii_rxc      (phy_rxc),
    .rgmii_rx_ctrl  (phy_rx_ctrl),
    .rgmii_rxd      (phy_rxd),
    .rgmii_txc      (phy_txc),
    .rgmii_tx_ctrl  (phy_tx_ctrl),
    .rgmii_txd      (phy_txd)
    );

//ARP module
arp_top                                             
   #(
    .MY_MAC     (MY_MAC), //
    .MY_IP      (MY_IP ),
    .DEST_MAC       (DEST_MAC),
    .DEST_IP        (DEST_IP)
    )
   arp_top_inst
   (
    .rst_n         (rst_n  ),
    
    .gmii_rxc      (gmii_rxc),
    .gmii_rxdv    (gmii_rxdv ),
    .gmii_rxd      (gmii_rxd   ),
    .gmii_txc      (gmii_txc),
    .gmii_txen    (arp_gmii_txen ),
    .gmii_txd      (arp_gmii_txd),
                    
    .arp_rx_done   (arp_rx_done),
    .arp_rx_type   (arp_rx_type),
    .source_mac    (source_mac    ),
    .source_ip     (source_ip     ),
    .arp_tx_en     (arp_tx_en  ),
    .arp_tx_type   (arp_tx_type),
    .destination_mac       (destination_mac    ),
    .desination_ip        (desination_ip     ),
    .tx_done       (arp_tx_done)
    );

//UDP module
udp_top                                             
   #(
    .MY_MAC     (MY_MAC), //
    .MY_IP      (MY_IP ),
    .DEST_MAC       (DEST_MAC),
    .DEST_IP        (DEST_IP)
    )
   udp_top_inst
   (
    .rst_n         (rst_n),  
    .gmii_rxc      (gmii_rxc),           
    .gmii_rxdv     (gmii_rxdv),         
    .gmii_rxd      (gmii_rxd),                   
    .gmii_txc      (gmii_txc ), 
    .gmii_txen     (udp_gmii_txen),         
    .gmii_txd      (udp_gmii_txd), //
    .rxd_pkt_done  (rxd_pkt_done),    
    .rxd_wr_en     (rxd_wr_en),     
    .rxd_wr_data   (rxd_wr_data),         
    .rxd_wr_byte_num  (rxd_wr_byte_num),      
    .tx_start_en   (tx_start_en),        
    .tx_data       (tx_data),         
    .tx_byte_num   (tx_byte_num),  
    .destination_mac       (destination_mac),
    .destination_ip        (desination_ip),    
    .tx_done       (udp_tx_done),        
    .tx_request        (tx_request)           
    ); 

//sync fifo
fifo_generator_0 fifo_generator_0_inst (
    .clk      (gmii_rxc),  // input wire clk
    .rst      (~rst_n),  // input wire rst
    .din      (rxd_wr_data),  // input wire [31 : 0] din
    .wr_en    (rxd_wr_en),  // input wire wr_en
    .rd_en    (tx_request),  // input wire rd_en
    .dout     (tx_data),  // output wire [31 : 0] dout
    .full     (),            // output wire full
    .empty    ()             // output wire empty
    );    

// eth rx tx control
eth_ctrl eth_ctrl_inst(
    .clk            (gmii_rxc),
    .rst_n          (rst_n),

    .arp_rx_done    (arp_rx_done   ),
    .arp_rx_type    (arp_rx_type   ),
    .arp_tx_en      (arp_tx_en     ),
    .arp_tx_type    (arp_tx_type   ),
    .arp_tx_done    (arp_tx_done   ),
    .arp_gmii_txen (arp_gmii_txen),
    .arp_gmii_txd   (arp_gmii_txd  ),
                     
    .udp_gmii_txen (udp_gmii_txen),
    .udp_gmii_txd   (udp_gmii_txd  ),
                     
    .gmii_txen     (gmii_txen ),
    .gmii_txd       (gmii_txd )
    );
    
    

endmodule
