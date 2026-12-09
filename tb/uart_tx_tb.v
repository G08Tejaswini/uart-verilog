`timescale 1ns/1ps

module uart_tx_tb;
    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] data_in;
    wire tick_wire;
    wire tx;
    wire tx_busy;

    // Instantiate the Baud Generator
    baud_gen #(
        .DIVISOR(10)
    ) baud_dut (
        .clk(clk),
        .rst(rst),
        .tick(tick_wire)
    );

    // Instantiate the Transmitter
    uart_tx dut(
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(data_in),
        .tick(tick_wire),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_tx_test.vcd");
        $dumpvars(0, uart_tx_tb);

        clk = 0;
        rst = 1;
        tx_start = 0;
        data_in = 8'b10101010; // AA

        #10 rst = 0;
        #10 tx_start = 1;
        #10 tx_start = 0;

        #1500 $finish; // Give it enough time for 10 bits
    end
endmodule
