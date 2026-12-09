module uart_rx(
    input clk,
    input rst,
    input rx,               
    input tick,             // <--- NEW: Input from the baud generator
    output reg [7:0] data_out, 
    output reg rx_done      
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state, next_state;
    reg [7:0] shift_reg;
    reg [2:0] bit_cnt;

    // State Register
    always @(posedge clk) begin
        if (rst) state <= IDLE;
        else     state <= next_state;
    end

    // Combinational Logic
    always @(*) begin
        next_state = state;
        rx_done = 1'b0;

        case (state)
            IDLE: begin
                if (rx == 1'b0) 
                    next_state = START;
            end
            
            START: begin
                if (tick) begin
                    if (rx == 1'b0) // Confirm it's a real start bit
                        next_state = DATA;
                    else 
                        next_state = IDLE; // False alarm
                end
            end
            
            DATA: begin
                if (tick) begin
                    if (bit_cnt == 3'd7) 
                        next_state = STOP;
                end
            end
            
            STOP: begin
                if (tick) begin 
                    rx_done = 1'b1;
                    next_state = IDLE;
                end
            end
        endcase
    end

    // Sequential Logic
    always @(posedge clk) begin
        if (rst) begin
            bit_cnt <= 3'd0;
            shift_reg <= 8'd0;
            data_out <= 8'd0;
        end else begin
            case (state) 
                IDLE: begin 
                    bit_cnt <= 3'd0;
                end 

                DATA: begin
                    if (tick) begin
                        shift_reg <= {rx, shift_reg[7:1]}; 
                        bit_cnt <= bit_cnt + 1;
                    end 
                end 

                STOP: begin
                    if (tick) begin
                        data_out <= shift_reg; 
                    end
                end  
            endcase                
        end
    end
endmodule
