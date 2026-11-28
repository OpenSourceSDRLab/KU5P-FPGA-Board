    module pll_clock(
        output reg [5:0] led, 
        input  wire       clk, 
        input  wire       rst_n 
    );

    reg [31:0] cnt;
    reg [2:0]  led_on_number;
    
    reg [5:0]led_reg;
    wire clk_100m;
    parameter CLOCK_FREQ  =50000000;
    parameter COUNTER_MAX_CNT=CLOCK_FREQ/2-1;//count time 0.5s
    
    
    clk_wiz_0 clk_wiz_0_inst
     (
     .clk_out1(clk_100m),
     .resetn(rst_n),
     .locked(),
    .clk_in1(clk)
    ); 
    //counter 1s
    always @(posedge clk_100m, negedge rst_n) begin
        if(!rst_n) begin
            cnt <= 'd0;
            led_on_number <= 'd0;
        end
        else begin
            cnt <= cnt + 1'b1;
            if(cnt == COUNTER_MAX_CNT) begin//count 0.5 s
                cnt <= 'd0;
                led_on_number <= led_on_number + 1'b1;
            end
        end
    end
    //indicate whitch led on 
    always @(*) begin
        case(led_on_number)
            'd0: led <= 6'b000001;
            'd1: led <= 6'b000010;
            'd2: led <= 6'b000100;
            'd3: led <= 6'b001000;
            'd4: led <= 6'b010000;
            'd5: led <= 6'b100000;
            default:;
        endcase
    end
endmodule


