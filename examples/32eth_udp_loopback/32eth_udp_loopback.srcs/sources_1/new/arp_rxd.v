//arp rxd module
module arp_rxd
   (
    input                clk        , // 
    input                rst_n      , //reset, active low
    input                gmii_rxdv , //GMII input data valid
    input        [7:0]   gmii_rxd   , //GMII input data
    output  reg          arp_rx_done, //ARP receive done signal
    output  reg          arp_rx_type, //ARP receive type 0: request  1: reply
    output  reg  [47:0]  source_mac    , //received source MAC address
    output  reg  [31:0]  source_ip       //received source IP address
    );
    
//board mac 
parameter  MY_MAC = 48'h12_34_56_78_90_ab;
//board ip 192.168.1.10
parameter MY_IP = {8'd192,8'd168,8'd1,8'd10};     
//parameter define
localparam state_idle     = 5'b0_0001; //idle state, waiting for the preamble
localparam state_preamble = 5'b0_0010; //receive preamble state
localparam state_eth_head = 5'b0_0100; //receive Ethernet frame header
localparam state_arp_data = 5'b0_1000; //receive ARP data
localparam state_rx_end   = 5'b1_0000; //receive done

localparam  ETH_TPYE = 16'h0806;     //Ethernet frame type ARP

//reg define
reg    [4:0]   cur_state ;
reg    [4:0]   next_state;
                         
reg            skip_en   ; //state transition enable
reg            error_en  ; //parse error flag
reg    [4:0]   cnt       ; //parse byte counter
reg    [47:0]  destination_mac_t ; //received destination MAC address
reg    [31:0]  destination_ip_t  ; //received destination IP address
reg    [47:0]  source_mac_t ; //received source MAC address
reg    [31:0]  source_ip_t  ; //received source IP address
reg    [15:0]  eth_type  ; //Ethernet type
reg    [15:0]  op_data   ; //opcode

//(three-process state machine) sequential process for state transitions
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        cur_state <=state_idle;  
    else
        cur_state <= next_state;
end

//combinational process for transition conditions
always @(*) begin
    next_state =state_idle;
    case(cur_state)
       state_idle : begin                     //wait for the preamble
            if(skip_en)next_state =state_preamble;
            else next_state =state_idle;    
        end
       state_preamble : begin                 //receive the preamble
            if(skip_en) next_state =state_eth_head;
            else if(error_en)next_state =state_rx_end;    
            else next_state =state_preamble;   
        end
       state_eth_head : begin                 //receive Ethernet frame header
            if(skip_en)next_state =state_arp_data;
            else if(error_en)next_state =state_rx_end;
            else next_state =state_eth_head;   
        end  
       state_arp_data : begin                  //receive ARP data
            if(skip_en)next_state =state_rx_end;
            else if(error_en)next_state =state_rx_end;
            else next_state =state_arp_data;   
        end                  
       state_rx_end : begin                   //receive done
            if(skip_en)next_state =state_idle;
            else next_state =state_rx_end;          
        end
        default : next_state =state_idle;
    endcase                                          
end    

//sequential state outputs: parse the Ethernet data
always @(posedge clk or negedge rst_n) begin
    if(rst_n==1'b0) begin
        skip_en <= 1'b0;
        error_en <= 1'b0;
        cnt <= 5'd0;
        destination_mac_t <= 48'd0;
        destination_ip_t <= 32'd0;
        source_mac_t <= 48'd0;
        source_ip_t <= 32'd0;        
        eth_type <= 16'd0;
        op_data <= 16'd0;
        arp_rx_done <= 1'b0;
        arp_rx_type <= 1'b0;
        source_mac <= 48'd0;
        source_ip <= 32'd0;
    end
    else begin
        skip_en <= 1'b0;
        error_en <= 1'b0;  
        arp_rx_done <= 1'b0;
        case(next_state)
           state_idle : begin                                  //first 8'h55 detected
                if((gmii_rxdv == 1'b1) && (gmii_rxd == 8'h55)) 
                    skip_en <= 1'b1;
            end
           state_preamble : begin
                if(gmii_rxdv) begin                         //parse the preamble
                    cnt <= cnt + 5'd1;
                    if((cnt < 5'd6) && (gmii_rxd != 8'h55))  //7 bytes of 8'h55
                        error_en <= 1'b1;
                    else if(cnt==5'd6) begin
                        cnt <= 5'd0;
                        if(gmii_rxd==8'hd5)                  //1 byte of 8'hd5
                            skip_en <= 1'b1;
                        else
                            error_en <= 1'b1;    
                    end  
                end  
            end
           state_eth_head : begin
                if(gmii_rxdv) begin
                    cnt <= cnt + 5'b1;
                    if(cnt < 5'd6) 
                        destination_mac_t <= {destination_mac_t[39:0],gmii_rxd};
                    else if(cnt == 5'd6) begin
                        //check whether the MAC address is the board MAC or the broadcast address
                        if((destination_mac_t != MY_MAC)
                            && (destination_mac_t != 48'hff_ff_ff_ff_ff_ff))           
                            error_en <= 1'b1;
                    end
                    else if(cnt == 5'd12) 
                        eth_type[15:8] <= gmii_rxd;          //Ethernet protocol type
                    else if(cnt == 5'd13) begin
                        eth_type[7:0] <= gmii_rxd;
                        cnt <= 5'd0;
                        if(eth_type[15:8] == ETH_TPYE[15:8]  //check for the ARP protocol
                            && gmii_rxd == ETH_TPYE[7:0])
                            skip_en <= 1'b1; 
                        else
                            error_en <= 1'b1;                       
                    end        
                end  
            end
           state_arp_data : begin
                if(gmii_rxdv) begin
                    cnt <= cnt + 5'd1;
                    if(cnt == 5'd6) 
                        op_data[15:8] <= gmii_rxd;           //opcode
                    else if(cnt == 5'd7)
                        op_data[7:0] <= gmii_rxd;
                    else if(cnt >= 5'd8 && cnt < 5'd14)      //source MAC address
                        source_mac_t <= {source_mac_t[39:0],gmii_rxd};
                    else if(cnt >= 5'd14 && cnt < 5'd18)     //source IP address
                        source_ip_t<= {source_ip_t[23:0],gmii_rxd};
                    else if(cnt >= 5'd24 && cnt < 5'd28)     //target IP address
                        destination_ip_t <= {destination_ip_t[23:0],gmii_rxd};
                    else if(cnt == 5'd28) begin
                        cnt <= 5'd0;
                        if(destination_ip_t == MY_IP) begin       //check destination IP address and opcode
                            if((op_data == 16'd1) || (op_data == 16'd2)) begin
                                skip_en <= 1'b1;
                                arp_rx_done <= 1'b1;
                                source_mac <= source_mac_t;
                                source_ip <= source_ip_t;
                                source_mac_t <= 48'd0;
                                source_ip_t <= 32'd0;
                                destination_mac_t <= 48'd0;
                                destination_ip_t <= 32'd0;
                                if(op_data == 16'd1)         
                                    arp_rx_type <= 1'b0;     //ARP request
                                else
                                    arp_rx_type <= 1'b1;     //ARP ack
                            end
                            else
                                error_en <= 1'b1;
                        end 
                        else
                            error_en <= 1'b1;
                    end
                end                                
            end
           state_rx_end : begin     
                cnt <= 5'd0;
                //rx one packet done  
                if(gmii_rxdv == 1'b0 && skip_en == 1'b0)
                    skip_en <= 1'b1; 
            end    
            default : ;
        endcase                                                        
    end
end

endmodule