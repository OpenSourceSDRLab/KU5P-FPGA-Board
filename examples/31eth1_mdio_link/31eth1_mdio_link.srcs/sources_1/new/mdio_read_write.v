/*********************************
MDIO SIMPLE READ WRITE
GET LINK STATE
******************************/
module mdio_read_write(
    input                clk           ,
    input                rst_n         ,
    input                rst_trig , //soft reset trigger
    input                done       , //read/write done
    input        [15:0]  read_data    , //data read
    input                read_ack     , //read acknowledge 0: acknowledged 1: not acknowledged
    output  reg          mdio_triger       , //start trigger
    output  reg          write_read      , //low = write, high = read
    output  reg  [4:0]   reg_addr       , //register address
    output  reg  [15:0]  write_data    , //data written to the register
    output       [1:0]   state_led             //LED LED shows the Ethernet link status
    );

parameter SOFT_RESET_CMD=16'hB100;
parameter REG_BMCR=5'h00;
parameter REG_BMSR=5'h01;
parameter REG_PHYSR=5'h11;
//reg define
reg          rst_trig_d0;    
reg          rst_trig_d1;    
(*mark_debug="true"*)reg          rst_trig_flag;   //soft_rst_trig trigger flag
(*mark_debug="true"*)reg  [23:0]  timer_cnt;       //timing counter
reg          timer_done;      //timer done
reg          start_next;      //flag: start reading the next register
(*mark_debug="true"*)reg          read_next;       //reading the next register
(*mark_debug="true"*)reg          link_error;      //link down or auto-negotiation not complete
(*mark_debug="true"*)reg  [2:0]   flow_cnt;        //flow control counter
(*mark_debug="true"*)reg  [1:0]   speed_status;    //link speed
//wire define
wire         pos_rst_trig;    //rst_trig posedge
//rst_trig  posedge
assign pos_rst_trig = ~rst_trig_d1 & rst_trig_d0;
//LED = 00 when not connected or connection failed
// 01:10Mbps  10:100Mbps  11:1000Mbps 00: other cases
assign state_led = link_error ? 2'b00: speed_status;
//delay soft_rst_trig by two cycles
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rst_trig_d0 <= 1'b0;
        rst_trig_d1 <= 1'b0;
    end
    else begin
        rst_trig_d0 <= rst_trig;
        rst_trig_d1 <= rst_trig_d0;
    end
end

//timing counter
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        timer_cnt <= 1'b0;
        timer_done <= 1'b0;
    end
    else begin
        if(timer_cnt == 24'd1_000_000 - 1'b1) begin
            timer_done <= 1'b1;
            timer_cnt <= 1'b0;
        end
        else begin
            timer_done <= 1'b0;
            timer_cnt <= timer_cnt + 1'b1;
        end
    end
end    

//soft-reset the MDIO interface on the reset signal and read the link status periodically
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        flow_cnt <= 3'd0;
        rst_trig_flag <= 1'b0;
        speed_status <= 2'b00;
        mdio_triger <= 1'b0; 
        write_read <= 1'b0; 
        reg_addr <= 1'b0;       
        write_data <= 1'b0; 
        start_next <= 1'b0; 
        read_next <= 1'b0; 
        link_error <= 1'b0;
    end
    else begin
        mdio_triger <= 1'b0; 
        if(pos_rst_trig)                      
            rst_trig_flag <= 1'b1;             //raise the soft reset trigger flag
        case(flow_cnt)
            2'd0 : begin
                if(rst_trig_flag) begin        //start the soft reset of the MDIO interface
                    mdio_triger <= 1'b1; 
                    write_read <= 1'b0; 
                    reg_addr <=REG_BMCR; 
                    write_data <= SOFT_RESET_CMD;    //Bit[15]=1'b1,means soft reset
                    flow_cnt <= 3'd1;
                end
                else if(timer_done) begin      //timer done: read the Ethernet link status
                    mdio_triger <= 1'b1; 
                    write_read <= 1'b1; 
                    reg_addr <= REG_BMSR; 
                    flow_cnt <= 3'd2;
                end
                else if(start_next) begin       //read the next register to get the link speed
                    mdio_triger <= 1'b1; 
                    write_read <= 1'b1; 
                    reg_addr <= REG_PHYSR; 
                    flow_cnt <= 3'd2;
                    start_next <= 1'b0; 
                    read_next <= 1'b1; 
                end
            end    
            2'd1 : begin
                if(done) begin              //MDIO soft reset done
                    flow_cnt <= 3'd0;
                    rst_trig_flag <= 1'b0;
                end
            end
            2'd2 : begin                       
                if(done) begin              //MDIO read operation done
                    if(read_ack == 1'b0 && read_next == 1'b0) //first register read, interface acknowledged,
                        flow_cnt <= 3'd3;                      //next register read, interface acknowledged
                    else if(read_ack == 1'b0 && read_next == 1'b1)begin 
                        read_next <= 1'b0;
                        flow_cnt <= 3'd4;
                    end
                    else begin
                        flow_cnt <= 3'd0;
                     end
                end    
            end
            2'd3 : begin                     
                flow_cnt <= 3'd0;          //link up and auto-negotiation complete
                if(read_data[5] == 1'b1 && read_data[2] == 1'b1)begin
                    start_next <= 1;
                    link_error <= 0;
                end
                else begin
                    link_error <= 1'b1;  
               end           
            end
            3'd4: begin
                flow_cnt <= 3'd0;
                if(read_data[15:14] == 2'b10)
                    speed_status <= 2'b11; //1000Mbps
                else if(read_data[15:14] == 2'b01) 
                    speed_status <= 2'b10; //100Mbps 
                else if(read_data[15:14] == 2'b00) 
                    speed_status <= 2'b01; //10Mbps
                else
                    speed_status <= 2'b00; //other cases
            end
        endcase
    end    
end    
    
endmodule
