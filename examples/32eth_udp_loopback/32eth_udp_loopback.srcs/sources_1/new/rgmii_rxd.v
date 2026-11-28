//rgmii rx data to gmii
module rgmii_rxd(
    //rgmii
    input              rgmii_rxc   , //RGMII receive clock
    input              rgmii_rx_ctrl, //RGMII receive data control
    input       [3:0]  rgmii_rxd   , //RGMII receive data
    //gmii
    output             gmii_rxc , //GMII receive clock
    output             gmii_rxdv  , //GMII receive data valid
    output      [7:0]  gmii_rxd      //GMII receive data
    );

wire         rgmii_rxc_buf;    //global clock IO buffer
wire  [1:0]  gmii_rxdv_t;        //two-bit GMII receive valid

assign gmii_rxdv = gmii_rxdv_t[0] & gmii_rxdv_t[1];

//to global clock net
BUFG BUFG_inst (
  .I            (rgmii_rxc),     // 1-bit input: Clock input
  .O            (gmii_rxc) // 1-bit output: Clock output
);

//rxc clock buffer to rxd data delay
BUFIO BUFIO_inst (
  .I            (rgmii_rxc),      // 1-bit input: Clock input
  .O            (rgmii_rxc_buf) // 1-bit output: Clock output
);
//IDDR ,DDR TO SDR
   IDDRE1 #(
      .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"), // IDDRE1 mode (OPPOSITE_EDGE, SAME_EDGE, SAME_EDGE_PIPELINED)
      .IS_CB_INVERTED(1'b1),          // Optional inversion for CB
      .IS_C_INVERTED(1'b0)            // Optional inversion for C
   ) IDDR_inst (
    .Q1       (gmii_rxdv_t[0]),         // 1-bit output for positive edge of clock
    .Q2       (gmii_rxdv_t[1]),         // 1-bit output for negative edge of clock
    .C        (rgmii_rxc_buf),        // 1-bit clock input
    .CB       (rgmii_rxc_buf),                   // 1-bit clock enable input
    .D        (rgmii_rx_ctrl),     // 1-bit DDR data input
    .R        (1'b0)                   // 1-bit reset
    );
genvar i;
generate for (i=0; i<4; i=i+1)
    begin
   IDDRE1 #(
      .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"), // IDDRE1 mode (OPPOSITE_EDGE, SAME_EDGE, SAME_EDGE_PIPELINED)
      .IS_CB_INVERTED(1'b1),          // Optional inversion for CB
      .IS_C_INVERTED(1'b0)            // Optional inversion for C
   ) IDDR_inst1 (
        .Q1       (gmii_rxd[i]),            // 1-bit output for positive edge of clock
        .Q2       (gmii_rxd[4+i]),          // 1-bit output for negative edge of clock
        .C        (rgmii_rxc_buf),        // 1-bit clock input rgmii_rxc_bufio
        .CB       (rgmii_rxc_buf),                   // 1-bit clock enable input
        .D        (rgmii_rxd[i]),     // 1-bit DDR data input
        .R        (1'b0)                   // 1-bit reset
    );
    end
endgenerate

endmodule