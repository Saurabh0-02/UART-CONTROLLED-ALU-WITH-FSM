`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.12.2026 22:57:09
// Design Name: 
// Module Name: UART_TX_TB
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////




module UART_TX_TB;

    reg clk_tb = 0;
    reg rst_tb = 1;
    reg [7:0] data_in_tb = 0;
    reg start_tb = 0;

    wire tx_tb;
    wire busy_tb;

    reg [7:0] received_data;
    integer i;

    localparam BIT_TIME_NS = 104167;

    UART_TX dut (
        .clk(clk_tb),
        .rst(rst_tb),
        .data_in(data_in_tb),
        .start(start_tb),
        .tx(tx_tb),
        .busy(busy_tb)
    );

    always #5 clk_tb = ~clk_tb;

    // Send one byte to the transmitter
    initial begin
        #20;
        rst_tb = 0;

        @(negedge clk_tb);
        data_in_tb = 8'hA6;
        start_tb = 1;

        @(negedge clk_tb);
        start_tb = 0;
    end

    // Check the serial output
    initial begin
        wait (rst_tb == 0);
        @(negedge tx_tb);

        #(BIT_TIME_NS/2);

        if (tx_tb !== 1'b0 || busy_tb !== 1'b1) begin
            $display("UART TX FAIL: start bit or busy incorrect");
            $finish;
        end

        // Read the 8 data bits, LSB first
        for (i = 0; i < 8; i = i + 1) begin
            #BIT_TIME_NS;
            received_data[i] = tx_tb;
        end

        // Check stop bit
        #BIT_TIME_NS;

        if (received_data !== 8'hA6 || tx_tb !== 1'b1) begin
            $display("UART TX FAIL: received %h", received_data);
            $finish;
        end

        // Check that transmission ends
        #BIT_TIME_NS;

        if (busy_tb !== 1'b0 || tx_tb !== 1'b1)
            $display("UART TX FAIL: busy or idle incorrect");
        else
            $display("UART TX PASS: transmitted %h", received_data);

        $finish;
    end

    // Timeout
    initial begin
        #(12 * BIT_TIME_NS);
        $display("UART TX FAIL: timeout");
        $finish;
    end

endmodule
