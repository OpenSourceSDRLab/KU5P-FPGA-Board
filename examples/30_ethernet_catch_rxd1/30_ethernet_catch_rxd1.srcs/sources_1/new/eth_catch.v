module eth_catch(
                input wire rstn,
				input wire [3:0]gmii_rxd,
				input wire gmii_rx_dv,
				input wire gmii_rx_clk,
				output wire [7:0]eth_data_rxd,
				output wire eth_rxd_valid_ddr_posedge,
				output wire eth_rxd_valid_ddr_negedge
				);

 //IDDR ,DDR TO SDR
   IDDRE1 #(
      .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"), // IDDRE1 mode (OPPOSITE_EDGE, SAME_EDGE, SAME_EDGE_PIPELINED)
      .IS_CB_INVERTED(1'b1),          // Optional inversion for CB
      .IS_C_INVERTED(1'b0)            // Optional inversion for C
   ) IDDR_inst (
    .Q1       (eth_rxd_valid_ddr_posedge),         // 1-bit output for positive edge of clock
    .Q2       (eth_rxd_valid_ddr_negedge),         // 1-bit output for negative edge of clock
    .C        (gmii_rx_clk),        // 1-bit clock input
    .CB       (gmii_rx_clk),                   // 1-bit clock enable input
    .D        (gmii_rx_dv),     // 1-bit DDR data input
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
            .Q1       (eth_data_rxd[i]),            // 1-bit output for positive edge of clock
            .Q2       (eth_data_rxd[4+i]),          // 1-bit output for negative edge of clock
            .C        (gmii_rx_clk),        // 1-bit clock input rgmii_rxc_bufio
            .CB       (gmii_rx_clk),                   // 1-bit clock enable input
            .D        (gmii_rxd[i]),     // 1-bit DDR data input
            .R        (1'b0)                   // 1-bit reset
        );
        end
    endgenerate  								  
endmodule  