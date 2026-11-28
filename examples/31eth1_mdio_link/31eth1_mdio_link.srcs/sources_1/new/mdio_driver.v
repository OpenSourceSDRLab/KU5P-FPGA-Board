/**************************************
MDIO DRIVER
*************************************/

module mdio_driver
    (
    input                clk       , //clock
    input                rst_n     , //reset, active low
    input                mdio_triger   , //start trigger
    input                write_read  , //low = write, high = read
    input        [4:0]   reg_addr   , //register address
    input        [15:0]  write_data, //data written to the register
    output  reg          done   , //read/write done
    output  reg  [15:0]  read_data, //data read
    output  reg          read_ack , //read acknowledge 0: acknowledged 1: not acknowledged
    output  reg          divid_clk   , //drive clock
    
    output  reg          phy_mdc   , //PHY management interface clock
    inout                phy_mdio    //PHY management interface bidirectional data
    );
localparam  PHY_ADDR = 5'b00001;//PHY address
localparam  CLK_DIVIDE  = 6'd10;//clock divider
localparam state_idle    = 6'b00_0001;  //idle state
localparam state_pre     = 6'b00_0010;  //send PRE (preamble)
localparam state_start   = 6'b00_0100;  //start state: send ST (start) + OP (opcode)
localparam state_addr    = 6'b00_1000;  //write address: send PHY address + register address
localparam state_wr_data = 6'b01_0000;  //TA+write data
localparam state_rd_data = 6'b10_0000;  //TA+read data

//reg define
reg    [5:0]  current_state ;
reg    [5:0]  next_state;

reg    [5:0]  clk_cnt   ;  //divider counter
reg   [15:0]  wr_data_t ;  //register the write data
reg    [4:0]  addr_t    ;  //register the register address
reg    [6:0]  cnt       ;  //counter
reg           state_done   ;  //state transition trigger
reg    [1:0]  op_code   ;  //opcode  2'b01 (write)  2'b10 (read)
reg           mdio_dir  ;  //MDIO data (SDA) direction control
reg           mdio_out  ;  //MDIO output signal
reg   [15:0]  rd_data_t ;  //buffer for the register read data

//wire 
wire   [5:0]  clk_divide ; //PHY_CLK divider factor

assign phy_mdio = mdio_dir ? mdio_out : 1'bz; //control the bidirectional IO direction

//divider factor divided by 2 gives the toggle count; toggle at half of the count period
assign clk_divide = CLK_DIVIDE >> 1;

//divide to get dri_clk
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        divid_clk <=  1'b0;
        clk_cnt <= 1'b0;
    end
    else if(clk_cnt == clk_divide[5:1] - 1'd1) begin
        clk_cnt <= 1'b0;
        divid_clk <= ~divid_clk;
    end
    else
        clk_cnt <= clk_cnt + 1'b1;
end

//generate PHY_MDC
always @(posedge divid_clk or negedge rst_n) begin
    if(!rst_n)
        phy_mdc <= 1'b1;
    else if(cnt[0] == 1'b0)
        phy_mdc <= 1'b1;
    else    
        phy_mdc <= 1'b0;  
end

//(three-process state machine) sequential process for state transitions
always @(posedge divid_clk or negedge rst_n) begin
    if(!rst_n)
        current_state <= state_idle;
    else
        current_state <= next_state;
end  

//combinational process for transition conditions
always @(*) begin
    next_state = state_idle;
    case(current_state)
        state_idle : begin
            if(mdio_triger)
                next_state = state_pre;
            else 
                next_state = state_idle;   
        end  
        state_pre : begin
            if(state_done)
                next_state = state_start;
            else
                next_state = state_pre;
        end
        state_start : begin
            if(state_done)
                next_state = state_addr;
            else
                next_state = state_start;
        end
        state_addr : begin
            if(state_done) begin
                if(op_code == 2'b01)                //MDIO write operation
                    next_state = state_wr_data;
                else
                    next_state = state_rd_data;        //MDIO read operation
            end
            else
                next_state = state_addr;
        end
        state_wr_data : begin
            if(state_done)
                next_state = state_idle;
            else
                next_state = state_wr_data;
        end        
        state_rd_data : begin
            if(state_done)
                next_state = state_idle;
            else
                next_state = state_rd_data;
        end                                                                          
        default : next_state = state_idle;
    endcase
  end

//sequential state outputs
always @(posedge divid_clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt <= 5'd0;
        op_code <= 1'b0;
        addr_t <= 1'b0;
        wr_data_t <= 1'b0;
        rd_data_t <= 1'b0;
        done <= 1'b0;
        state_done <= 1'b0; 
        read_data <= 1'b0;
        read_ack <= 1'b1;
        mdio_dir <= 1'b0;
        mdio_out <= 1'b1;
    end
    else begin
        state_done <= 1'b0 ;                            
        cnt     <= cnt +1'b1 ;          
        case(current_state)
            state_idle : begin
                mdio_out <= 1'b1;                     
                mdio_dir <= 1'b0;                     
                done <= 1'b0;                     
                cnt <= 7'b0;  
                if(mdio_triger) begin
                    op_code <= {write_read,~write_read}; //OP_CODE: 2'b01(write)  2'b10 (read)
                    addr_t <= reg_addr;
                    wr_data_t <= write_data;
                    read_ack <= 1'b1;
                end     
            end 
            state_pre : begin                          //send preamble: 32 ones
                mdio_dir <= 1'b1;                   //switch MDIO pin direction: output
                mdio_out <= 1'b1;                   //MDIO drive the pin high
                if(cnt == 7'd62) 
                    state_done <= 1'b1;
                else if(cnt == 7'd63)
                    cnt <= 7'b0;
            end            
            state_start  : begin
                case(cnt)
                    7'd1 : mdio_out <= 1'b0;        //send start 2'b01
                    7'd3 : mdio_out <= 1'b1; 
                    7'd5 : mdio_out <= op_code[1];  //send opcode
                    7'd6 : state_done <= 1'b1;
                    7'd7 : begin
                               mdio_out <= op_code[0];
                               cnt <= 7'b0;  
                           end    
                    default : ;
                endcase
            end    
            state_addr : begin
                case(cnt)
                    7'd1 : mdio_out <= PHY_ADDR[4]; //send PHY address
                    7'd3 : mdio_out <= PHY_ADDR[3];
                    7'd5 : mdio_out <= PHY_ADDR[2];
                    7'd7 : mdio_out <= PHY_ADDR[1];  
                    7'd9 : mdio_out <= PHY_ADDR[0];
                    7'd11: mdio_out <= addr_t[4];  //send register address
                    7'd13: mdio_out <= addr_t[3];
                    7'd15: mdio_out <= addr_t[2];
                    7'd17: mdio_out <= addr_t[1];  
                    7'd18: state_done <= 1'b1;
                    7'd19: begin
                               mdio_out <= addr_t[0]; 
                               cnt <= 7'd0;
                           end    
                    default : ;
                endcase                
            end    
            state_wr_data : begin
                case(cnt)
                    7'd1 : mdio_out <= 1'b1;         //send TA, write operation (2'b10)
                    7'd3 : mdio_out <= 1'b0;
                    7'd5 : mdio_out <= wr_data_t[15];//send register write data
                    7'd7 : mdio_out <= wr_data_t[14];
                    7'd9 : mdio_out <= wr_data_t[13];
                    7'd11: mdio_out <= wr_data_t[12];
                    7'd13: mdio_out <= wr_data_t[11];
                    7'd15: mdio_out <= wr_data_t[10];
                    7'd17: mdio_out <= wr_data_t[9];
                    7'd19: mdio_out <= wr_data_t[8];
                    7'd21: mdio_out <= wr_data_t[7];
                    7'd23: mdio_out <= wr_data_t[6];
                    7'd25: mdio_out <= wr_data_t[5];
                    7'd27: mdio_out <= wr_data_t[4];
                    7'd29: mdio_out <= wr_data_t[3];
                    7'd31: mdio_out <= wr_data_t[2];
                    7'd33: mdio_out <= wr_data_t[1];
                    7'd35: mdio_out <= wr_data_t[0];
                    7'd37: begin
                        mdio_dir <= 1'b0;
                        mdio_out <= 1'b1;
                    end
                    7'd39: state_done <= 1'b1;           
                    7'd40: begin
                               cnt <= 7'b0;
                               done <= 1'b1;      //write done, raise op_done
                           end    
                    default : ;
                endcase    
            end
            state_rd_data : begin
                case(cnt)
                    7'd1 : begin
                        mdio_dir <= 1'b0;            //MDIO switch the pin to input
                        mdio_out <= 1'b1;
                    end
                    7'd2 : ;                         //TA[1] bit: high impedance, no action
                    7'd4 : read_ack <= phy_mdio;     //TA[0] bit, 0 (ACK) 1 (NACK)
                    7'd6 : rd_data_t[15] <= phy_mdio; //receive register data
                    7'd8 : rd_data_t[14] <= phy_mdio;
                    7'd10: rd_data_t[13] <= phy_mdio;
                    7'd12: rd_data_t[12] <= phy_mdio;
                    7'd14: rd_data_t[11] <= phy_mdio;
                    7'd16: rd_data_t[10] <= phy_mdio;
                    7'd18: rd_data_t[9] <= phy_mdio;
                    7'd20: rd_data_t[8] <= phy_mdio;
                    7'd22: rd_data_t[7] <= phy_mdio;
                    7'd24: rd_data_t[6] <= phy_mdio;
                    7'd26: rd_data_t[5] <= phy_mdio;
                    7'd28: rd_data_t[4] <= phy_mdio;
                    7'd30: rd_data_t[3] <= phy_mdio;
                    7'd32: rd_data_t[2] <= phy_mdio;
                    7'd34: rd_data_t[1] <= phy_mdio;
                    7'd36: rd_data_t[0] <= phy_mdio;
                    7'd39: state_done <= 1'b1;
                    7'd40: begin
                        done <= 1'b1;             //read done, raise op_done
                        read_data <= rd_data_t;
                        rd_data_t <= 16'd0;
                        cnt <= 7'd0;
                    end
                    default : ;
                endcase   
            end                
            default : ;
        endcase               
    end
end                    

endmodule
