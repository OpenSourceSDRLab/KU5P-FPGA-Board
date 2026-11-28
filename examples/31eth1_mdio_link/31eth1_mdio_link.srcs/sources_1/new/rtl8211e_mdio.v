/*******************************************
RTL8211E MDIO Ethernet link status example
*******************************************/
module rtl8211e_mdio(
    input          sys_clk  ,
    input          sys_rst_n,
    //MDIO
    output         phy_mdc  , //MDIO CLK
    inout          phy_mdio , //MDIO DATA 
    output         phy_rst_n, //PHY RST
    input          triger_key, //triger 
    output  [1:0]  state_led        //phy speed indicade
    );

wire          mdio_triger    ;  //triger satrt
wire          write_read   ;  //0 is write,1 is read
(*mark_debug="true"*)wire  [4:0]   reg_addr    ;  //phy reg addr
(*mark_debug="true"*)wire  [15:0]  write_data ;  //write data
wire          done    ;  //read/write done
(*mark_debug="true"*)wire  [15:0]  read_data ;  //readout data
(*mark_debug="true"*)wire          read_ack  ;  //read ack
wire          mdio_divid_clk    ;  //mdio clk

//hard reset
assign eth_rst_n = sys_rst_n;
parameter MDIO_CLK_DIVIDE='d10;//10 DIV

mdio_driver mdio_driver_inst1(
    .clk        (sys_clk),
    .rst_n      (sys_rst_n),
    .mdio_triger    (mdio_triger   ),
    .write_read   (write_read  ),   
    .reg_addr    (reg_addr   ),   
    .write_data (write_data),   
    .done    (done   ),   
    .read_data (read_data),   
    .read_ack  (read_ack ),   
    .divid_clk  (mdio_divid_clk   ),    
    .phy_mdc    (phy_mdc   ),   
    .phy_mdio   (phy_mdio  )   
);      

//MDIO interface read/write control
mdio_read_write  mdio_read_write_inst1(
    .clk           (mdio_divid_clk),  
    .rst_n         (sys_rst_n ),  
    .rst_trig (triger_key ),  
    .done       (done   ),  
    .read_data    (read_data),  
    .read_ack     (read_ack ),  
    .mdio_triger   (mdio_triger   ),  
    .write_read      (write_read  ),  
    .reg_addr       (reg_addr   ),  
    .write_data    (write_data),  
    .state_led           (state_led       )
);      

endmodule
