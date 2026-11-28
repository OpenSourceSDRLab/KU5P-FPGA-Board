//port ddr to sdr,4bit to 8bit rgmii<->gmii
module gmii_to_rgmii(
    //GMII
    output             gmii_rxc , //GMII receive clock
    output             gmii_rxdv  , //GMII receive data valid
    output      [7:0]  gmii_rxd    , //GMII receive data
    output             gmii_txc , //GMII transmit clock
    input              gmii_txen  , //GMII transmit data enable
    input       [7:0]  gmii_txd    , //GMII send data
    //RGMII 
    input              rgmii_rxc   , //RGMII receive clock
    input              rgmii_rx_ctrl, //RGMII receive data control
    input       [3:0]  rgmii_rxd   , //RGMII receive data
    output             rgmii_txc   , //RGMII transmit clock
    output             rgmii_tx_ctrl, //RGMII transmit data control
    output      [3:0]  rgmii_txd     //RGMII send data
    );

assign gmii_txc = gmii_rxc;

//RGMII RX DATA
rgmii_rxd rgmii_rxd_inst(
    .gmii_rxc      (gmii_rxc),
    .rgmii_rxc     (rgmii_rxc   ),
    .rgmii_rx_ctrl  (rgmii_rx_ctrl),
    .rgmii_rxd     (rgmii_rxd   ),
    .gmii_rxdv    (gmii_rxdv ),
    .gmii_rxd      (gmii_rxd   )
    );

//RGMII TX DATA
rgmii_txd rgmii_txd_inst(
    .gmii_txc      (gmii_txc ),
    .gmii_txen    (gmii_txen  ),
    .gmii_txd      (gmii_txd    ),
    .rgmii_txc     (rgmii_txc   ),
    .rgmii_tx_ctrl (rgmii_tx_ctrl),
    .rgmii_txd     (rgmii_txd   )
    );

endmodule