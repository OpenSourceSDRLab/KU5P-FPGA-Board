//UDP RX DATA module
module udp_rxd(
    input                clk         ,    //clock
    input                rst_n       ,    //reset, active low
    input                gmii_rxdv  ,    //GMII input data valid
    input        [7:0]   gmii_rxd    ,    //GMII input data
    output  reg          rxd_pkt_done,    //a complete Ethernet packet has been received
    output  reg          rxd_wr_en      ,    //receive data enable
    output  reg  [31:0]  rxd_wr_data    ,    //received data
    output  reg  [15:0]  rxd_wr_byte_num     //number of valid bytes received, unit: byte
    );

//board mac 
parameter  MY_MAC = 48'h12_34_56_78_90_ab;     
//board ip 192.168.1.10
parameter  MY_IP  = {8'd192,8'd168,8'd1,8'd10};  

localparam state_idle     = 7'b000_0001; //idle state, waiting for the preamble
localparam state_preamble = 7'b000_0010; //receive preamble state
localparam state_eth_head = 7'b000_0100; //receive Ethernet frame header
localparam state_ip_head  = 7'b000_1000; //receive IP header
localparam state_udp_head = 7'b001_0000; //receive UDP header
localparam state_rx_data  = 7'b010_0000; //receive payload
localparam state_rx_end   = 7'b100_0000; //receive done

localparam  ETH_TYPE    = 16'h0800   ; //Ethernet protocol type: IP

//reg define
reg  [6:0]   cur_state       ;
reg  [6:0]   next_state      ;
                             
reg          skip_en         ; //state transition enable
reg          error_en        ; //parse error flag
reg  [4:0]   cnt             ; //parse byte counter
reg  [47:0]  destination_mac         ; //destination MAC address
reg  [15:0]  eth_type        ; //Ethernet type
reg  [31:0]  destination_ip          ; //destination IP address
reg  [5:0]   ip_head_byte_num; //IP header length
reg  [15:0]  udp_byte_num    ; //UDP length
reg  [15:0]  data_byte_num   ; //data length
reg  [15:0]  data_cnt        ; //valid data counter
reg  [1:0]   rxd_wr_en_cnt      ; //8bit 32-bit conversion counter

//(three-process state machine) sequential process for state transitions
always @(posedge clk or negedge rst_n) begin
    if(rst_n==1'b0)cur_state <=state_idle;  
    else cur_state <= next_state;
end

//combinational process for transition conditions
always @(*) begin
    next_state =state_idle;
    case(cur_state)
       state_idle : begin                                     //wait for the preamble
            if(skip_en)  next_state =state_preamble;
            else next_state =state_idle;    
        end
       state_preamble : begin                                 //receive the preamble
            if(skip_en)  next_state =state_eth_head;
            else if(error_en) next_state =state_rx_end;    
            else next_state =state_preamble;    
        end
       state_eth_head : begin                                 //receive Ethernet frame header
            if(skip_en) next_state =state_ip_head;
            else if(error_en) next_state =state_rx_end;
            else next_state =state_eth_head;           
        end  
       state_ip_head : begin                                  //receive IP header
            if(skip_en)next_state =state_udp_head;
            else if(error_en) next_state =state_rx_end;
            else next_state =state_ip_head;       
        end 
       state_udp_head : begin                                 //receive UDP header
            if(skip_en)next_state =state_rx_data;
            else next_state =state_udp_head;    
        end                
       state_rx_data : begin                                  //receive payload
            if(skip_en) next_state =state_rx_end;
            else next_state =state_rx_data;    
        end                           
       state_rx_end : begin                                   //receive done
            if(skip_en)next_state =state_idle;
            else next_state =state_rx_end;          
        end
        default : next_state =state_idle;
    endcase                                          
end    

//parse data
always @(posedge clk or negedge rst_n) begin
    if(rst_n==1'b0) begin
        skip_en <= 1'b0;
        error_en <= 1'b0;
        cnt <= 5'd0;
        destination_mac <= 48'd0;
        eth_type <= 16'd0;
        destination_ip <= 32'd0;
        ip_head_byte_num <= 6'd0;
        udp_byte_num <= 16'd0;
        data_byte_num <= 16'd0;
        data_cnt <= 16'd0;
        rxd_wr_en_cnt <= 2'd0;
        rxd_wr_en <= 1'b0;
        rxd_wr_data <= 32'd0;
        rxd_pkt_done <= 1'b0;
        rxd_wr_byte_num <= 16'd0;
    end
    else begin
        skip_en <= 1'b0;
        error_en <= 1'b0;  
        rxd_wr_en <= 1'b0;
        rxd_pkt_done <= 1'b0;
        case(next_state)
           state_idle : begin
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
                        destination_mac <= {destination_mac[39:0],gmii_rxd}; //destination MAC address
                    else if(cnt == 5'd12) 
                        eth_type[15:8] <= gmii_rxd;          //Ethernet protocol type
                    else if(cnt == 5'd13) begin
                        eth_type[7:0] <= gmii_rxd;
                        cnt <= 5'd0;
                        //check whether the MAC address is the board MAC or the broadcast address
                        if(((destination_mac == MY_MAC) ||(destination_mac == 48'hff_ff_ff_ff_ff_ff))
                       && eth_type[15:8] == ETH_TYPE[15:8] && gmii_rxd == ETH_TYPE[7:0])            
                            skip_en <= 1'b1;
                        else
                            error_en <= 1'b1;
                    end        
                end  
            end
           state_ip_head : begin
                if(gmii_rxdv) begin
                    cnt <= cnt + 5'd1;
                    if(cnt == 5'd0)
                        ip_head_byte_num <= {gmii_rxd[3:0],2'd0};
                    else if((cnt >= 5'd16) && (cnt <= 5'd18))
                        destination_ip <= {destination_ip[23:0],gmii_rxd};   //destination IP address
                    else if(cnt == 5'd19) begin
                        destination_ip <= {destination_ip[23:0],gmii_rxd}; 
                        //check whether the IP address is the board IP address
                        if((destination_ip[23:0] == MY_IP[31:8])
                            && (gmii_rxd == MY_IP[7:0])) begin  
                            if(cnt == ip_head_byte_num - 1'b1) begin
                                skip_en <=1'b1;                     
                                cnt <= 5'd0;
                            end                             
                        end    
                        else begin            
                        //IP error, stop parsing
                            error_en <= 1'b1;               
                            cnt <= 5'd0;
                        end                                                  
                    end                          
                    else if(cnt == ip_head_byte_num - 1'b1) begin 
                        skip_en <=1'b1;                      //IP header parsed
                        cnt <= 5'd0;                    
                    end    
                end                                
            end 
           state_udp_head : begin
                if(gmii_rxdv) begin
                    cnt <= cnt + 5'd1;
                    if(cnt == 5'd4)
                        udp_byte_num[15:8] <= gmii_rxd;      //parse UDP length
                    else if(cnt == 5'd5)
                        udp_byte_num[7:0] <= gmii_rxd;
                    else if(cnt == 5'd7) begin
                        //payload length (the UDP header is 8 bytes, so subtract 8)
                        data_byte_num <= udp_byte_num - 16'd8;    
                        skip_en <= 1'b1;
                        cnt <= 5'd0;
                    end  
                end                 
            end          
           state_rx_data : begin         
                //receive data and pack it into 32 bits
                if(gmii_rxdv) begin
                    data_cnt <= data_cnt + 16'd1;
                    rxd_wr_en_cnt <= rxd_wr_en_cnt + 2'd1;
                    if(data_cnt == data_byte_num - 16'd1) begin
                        skip_en <= 1'b1;                    //payload received
                        data_cnt <= 16'd0;
                        rxd_wr_en_cnt <= 2'd0;
                        rxd_pkt_done <= 1'b1;               
                        rxd_wr_en <= 1'b1;                     
                        rxd_wr_byte_num <= data_byte_num;
                    end    
                    //earlier bytes are placed in the high bits of rxd_wr_data; when the length is not a multiple of 4,
                    //the low bits are invalid; use the byte count (rxd_wr_byte_num) to tell
                    if(rxd_wr_en_cnt == 2'd0)
                        rxd_wr_data[31:24] <= gmii_rxd;
                    else if(rxd_wr_en_cnt == 2'd1)
                        rxd_wr_data[23:16] <= gmii_rxd;
                    else if(rxd_wr_en_cnt == 2'd2) 
                        rxd_wr_data[15:8] <= gmii_rxd;        
                    else if(rxd_wr_en_cnt==2'd3) begin
                        rxd_wr_en <= 1'b1;
                        rxd_wr_data[7:0] <= gmii_rxd;
                    end    
                end  
            end    
           state_rx_end : begin //packet received
                if(gmii_rxdv == 1'b0 && skip_en == 1'b0)
                    skip_en <= 1'b1; 
            end    
            default : ;
        endcase                                                        
    end
end

endmodule