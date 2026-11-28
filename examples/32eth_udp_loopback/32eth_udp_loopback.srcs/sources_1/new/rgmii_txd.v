//tx gmii to rgmii 
module rgmii_txd(
    //GMII
    input              gmii_txc , //GMII transmit clock
    input              gmii_txen  , //GMII output data valid
    input       [7:0]  gmii_txd    , //GMII output data
    //RGMII
    output             rgmii_txc   , //RGMII transmit data clock
    output             rgmii_tx_ctrl, //RGMII output data valid
    output      [3:0]  rgmii_txd     //RGMII output data
    );
assign rgmii_txc = gmii_txc;

// TX CTRL DDR OUTPUT
ODDRE1 #(
   .IS_C_INVERTED(1'b0),      // Optional inversion for C
   .IS_D1_INVERTED(1'b0),     // Unsupported, do not use
   .IS_D2_INVERTED(1'b0),     // Unsupported, do not use
   .SRVAL(1'b0)               // Initializes the ODDRE1 Flip-Flops to the specified value (1'b0, 1'b1)
) ODDR_inst (
    .Q             (rgmii_tx_ctrl), // 1-bit DDR output
    .C             (gmii_txc),  // 1-bit clock input
    .D1            (gmii_txen),   // 1-bit data input (positive edge)
    .D2            (gmii_txen),   // 1-bit data input (negative edge)
    .SR             (1'b0)         // 1-bit reset
); 
genvar i;
generate for (i=0; i<4; i=i+1)  //TXD DDR OUTPUT
    begin : txd_ddr
        ODDRE1 #(
           .IS_C_INVERTED(1'b0),      // Optional inversion for C
           .IS_D1_INVERTED(1'b0),     // Unsupported, do not use
           .IS_D2_INVERTED(1'b0),     // Unsupported, do not use
           .SRVAL(1'b0)               // Initializes the ODDRE1 Flip-Flops to the specified value (1'b0, 1'b1)
        )  ODDR_inst1 (
            .Q             (rgmii_txd[i]), // 1-bit DDR output
            .C             (gmii_txc),  // 1-bit clock input
            .D1            (gmii_txd[i]),  // 1-bit data input (positive edge)
            .D2            (gmii_txd[4+i]),// 1-bit data input (negative edge)
            .SR             (1'b0)         // 1-bit reset
        );        
    end
endgenerate

endmodule