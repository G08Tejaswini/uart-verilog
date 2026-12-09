`timescale 1ns/1ps

module uart_rx_tb;
    // Testbench signals (what we drive)
    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] data_in;

    // Wires connecting the TX and RX
    wire tx_wire;    // Connects TX out to RX in
    wire tx_busy;    // From TX
    
    // Receiver outputs (what we check)
    wire [7:0] rx_data_out;
    wire rx_done;
    wire tick_wire; // From Baud Generator

    // Instantiate the Baud Generator
    baud_gen #(
        .DIVISOR(10)
    ) baud_dut (
        .clk(clk),
        .rst(rst),
        .tick(tick_wire)
    );

    // Instantiate the Transmitter (TX)
    uart_tx tx_dut(
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(data_in),
        .tx(tx_wire),       // Connect TX output to our wire
        .tick(tick_wire),
        .tx_busy(tx_busy)
    );

    // Instantiate the Receiver (RX)
    uart_rx rx_dut(
        .clk(clk),
        .rst(rst),
        .rx(tx_wire),       // Connect our wire to RX input!
        .data_out(rx_data_out),
        .tick(tick_wire),
        .rx_done(rx_done)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_rx_test.vcd");
        $dumpvars(0, uart_rx_tb);

        // 1. Initialize everything
        clk = 0;
        rst = 1;
        tx_start = 0;
        data_in = 8'b10101010; // The byte we want to send (AA)

        // 2. Release Reset
        #10 rst = 0;

        // 3. Tell the Transmitter to send the byte
        #10 tx_start = 1;
        #10 tx_start = 0;

        // 4. Wait for the Receiver to finish decoding
        #1200;

        // 5. Automatic check!
        $display("-----------------------------------------");
        if (rx_data_out == data_in) begin
            $display("SUCCESS! Transmitted: %h, Received: %h", data_in, rx_data_out);
        end else begin
            $display("FAIL! Transmitted: %h, Received: %h", data_in, rx_data_out);
        end
        $display("-----------------------------------------");

        $finish;
    end
endmodule
