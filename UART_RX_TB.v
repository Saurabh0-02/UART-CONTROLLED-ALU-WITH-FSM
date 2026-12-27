`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.03.2026 17:27:24
// Design Name: 
// Module Name: UART_RX_TB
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

module UART_RX_TB;

    localparam integer BIT_TIME_NS = 104167; // One bit at 9600 baud

    reg clk_tb, rst_tb, rx_tb;
    wire [7:0] data_out_tb;
    wire data_valid_tb;

    UART_RX dut (
        .clk(clk_tb),
        .rst(rst_tb),
        .rx(rx_tb),
        .data_out(data_out_tb),
        .data_valid(data_valid_tb)
    );

    initial clk_tb = 1'b0;
    always #5 clk_tb = ~clk_tb;  // 10 ns period = 100 MHz

    task send_uart_byte;
        input [7:0] data;
        integer i;
        begin
            rx_tb = 1'b0;       // Start bit
            #BIT_TIME_NS;

            for (i = 0; i < 8; i = i + 1) begin
                rx_tb = data[i]; // Send LSB first
                #BIT_TIME_NS;
            end

            rx_tb = 1'b1;       // Stop bit
            #BIT_TIME_NS;
        end
    endtask

    // Send the serial frame.
    initial begin
        rx_tb  = 1'b1;          // UART idle is high
        rst_tb = 1'b1;
        #20;
        rst_tb = 1'b0;

        #100;
        send_uart_byte(8'hA6);
    end

    // Check the received byte and the valid pulse.
    initial begin
        @(posedge data_valid_tb);
        #1;
        if (data_out_tb !== 8'hA6) begin
            $display("UART RX FAIL: expected A6, got %h", data_out_tb);
            $finish;
        end

        @(posedge clk_tb);
        #1;
        if (data_valid_tb !== 1'b0)
            $display("UART RX FAIL: data_valid stayed high");
        else
            $display("UART RX PASS: received A6, valid lasted one clock");

        $finish;
    end

    initial begin
        #(12 * BIT_TIME_NS);
        $display("UART RX FAIL: no received byte (timeout)");
        $finish;
    end

endmodule