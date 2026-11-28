//Debounced button controls an LED
module key_led_top(
            input wire clk,
            input wire rst_n,
            input wire key,
            output wire [5:0]led
    );
    reg[5:0]led_counter_reg;
    reg [31:0]timeout_counter_reg;
    reg [2:0]state_reg;
    reg key_pre_reg;
    reg key_now_reg;
    wire negedge_key;
    
    parameter CLOCK_FRQ=50000000; 
    parameter STATE_IDLE=3'b000;
    parameter STATE_WAIT=3'b001;
    parameter STATE_DONE=3'b010;  
    parameter DEBUNCE_TIME=CLOCK_FRQ/100;//10ms debounce time: CLOCK_FRQ counts take 1 s, divided by 100 gives 10 ms
    
    assign led=led_counter_reg;
    
   //button falling edge detection with two registers
   //a change from 1 to 0 means the button was pressed; negedge_key pulses for one cycle
    assign negedge_key=((key_pre_reg==1'b1)&&(key_now_reg==1'b0))?1'b1:1'b0;
    always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            key_pre_reg<=1'b0;
            key_now_reg<=1'b0;
        end
        else begin
            key_pre_reg<=key_now_reg;
            key_now_reg<=key;
        end
    end
    //two-process state machine, part 1: state register
    //no falling edge detected: IDLE
    //falling edge detected: timeout_counter_reg counts until DEBUNCE_TIME
    //when counting ends go to STATE_DONE, which returns to IDLE
   always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
          state_reg<=STATE_IDLE;
        end
        else begin
            case(state_reg)
            STATE_IDLE:begin
                if(negedge_key==1'b1)begin
                    timeout_counter_reg<=32'd0;
                    state_reg<=STATE_WAIT;
                end
            end
            STATE_WAIT:begin
                if(timeout_counter_reg<DEBUNCE_TIME)timeout_counter_reg<=timeout_counter_reg+'d1;
                else state_reg<=STATE_DONE;
            end
            STATE_DONE:begin
                state_reg<=STATE_IDLE;
                timeout_counter_reg<=32'd0;
            end
            default:;
            endcase
        end
    end
    //STATE_DONE state means 10 ms have passed since the falling edge
    //10 ms after the press, check that the key is still pressed and increment the LED counter
    always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            led_counter_reg<=8'd0;
        end
        else if((state_reg==STATE_DONE)&&(key==1'b0))led_counter_reg<=led_counter_reg+8'd1;
    end
    
endmodule
