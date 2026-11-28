module user_ip_test(
                    input wire clk,
                    input wire rst_n,
                    output wire [5:0]led
    );

      breath_led_0 breath_led_0_inst
       (
    .clk(clk),
    .rst_n(rst_n),
    .led(led)
  );
endmodule