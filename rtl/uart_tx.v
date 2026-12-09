module uart_tx(
    input clk,
    input rst,
    input tx_start,
    input [7:0] data_in,
    input tick,
    output reg tx,
    output reg tx_busy
);
    //defining states 
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;

    
    reg [1:0] state;
    reg [1:0] next_state;
    reg [7:0] shift_reg;
    reg [3:0] bit_cnt;
    reg load;
    reg shift;

    //state logic  sequential logic
    always @(posedge clk)begin 
        if(rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    //state logic combinational logic
    always @(*)begin
        next_state = state;
        tx = 1'b1;
        tx_busy = 1'b0;
        shift = 1'b0;
        load = 1'b0;

        case(state)
            IDLE: begin
                
                tx_busy = 1'b0;
                
                if(tx_start) begin
                    next_state = START;
                    load = 1'b1;
                    
                end
            end  
            
            START: begin
                tx = 1'b0;
                tx_busy = 1'b1;
                if(tick) begin                    
                    next_state = DATA;
                end                
            end 

            DATA: begin
                tx = shift_reg[0];
                tx_busy = 1'b1;
                shift = 1'b1;
                if(tick) begin
                    if(bit_cnt == 3'd7) 
                        next_state = STOP;
                    else
                        next_state = DATA;
                end 
            end 
        

            STOP: begin
                tx = 1'b1;
                tx_busy = 1'b1;
                if(tick) begin
                    
                    next_state = IDLE;
                end
            end 
        endcase
    end 

    //sequential logic for shift register 
    always @(posedge clk) begin
        if(load)
            shift_reg <= data_in;
        else if(shift && tick)
            shift_reg <= {1'b0, shift_reg[7:1]};
    end 

    //sequential logic for bit counter
    always @(posedge clk) begin
        if(rst)
            bit_cnt <= 3'd0;
        else if(state ==START)
            bit_cnt <= 3'd0;
        else if(state == DATA && tick)
            bit_cnt <= bit_cnt + 1'b1;
    end 

endmodule 
