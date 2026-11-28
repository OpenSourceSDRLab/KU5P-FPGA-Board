module led_stream(
    output reg [5:0] led,  // LED4 to LED1, 1 on, 0 off
    input            clk,  // FPGA PL clock, 50 MHz
    input            rst_n // FPGA reset pin
);
/****************************************//*
LED Running LED example
*//*****************************************/
 reg [31:0] cnt;
 reg [2:0]  led_on_number;
parameter CLOCK_FREQ  =50000000; //clock input 50000000
parameter COUNTER_MAX_CNT=CLOCK_FREQ/2-1;//change time 0.5s
//counter 1s
    always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            cnt <= 32'd0;
            led_on_number <= 3'd0;
        end
        else begin
            cnt <= cnt + 1'b1;
            if(cnt == COUNTER_MAX_CNT) begin//count to 0.5s
                cnt <= 32'd0;
                if(led_on_number<'d5)led_on_number <= led_on_number + 1'b1;
                else led_on_number <='d0;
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
            
            
