module baud_gen #(parameter DIVISOR = 10) (
    input clk,
    input rst,
    output reg tick
);
    reg [15:0] counter;

    always @(posedge clk) begin
        if (rst) begin
            counter <= 0;
            tick <= 0;
        end else begin
            if (counter == DIVISOR - 1) begin
                counter <= 0;
                tick <= 1'b1; // Pulse high for 1 clock cycle
            end else begin
                counter <= counter + 1;
                tick <= 1'b0;
            end
        end
    end
endmodule
