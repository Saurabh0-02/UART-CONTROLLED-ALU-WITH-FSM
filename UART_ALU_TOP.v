`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.12.2026 23:15:02
// Design Name: 
// Module Name: UART_ALU_TOP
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




module UART_ALU_TOP #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire rx,
    output wire tx
);

    wire [7:0] rx_data;
    wire rx_valid;

    wire [7:0] result;
    wire zero;
    wire cmd_valid;
    wire tx_busy;

    // UART Receiver
    UART_RX #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_rx (
        .clk(clk),
        .rst(reset),
        .rx(rx),
        .data_out(rx_data),
        .data_valid(rx_valid)
    );

    // FSM and ALU
    ALU_FSM_TOP u_core (
        .clk(clk),
        .reset(reset),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .result(result),
        .zero(zero),
        .cmd_valid(cmd_valid)
    );

    // UART Transmitter
    UART_TX #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_tx (
        .clk(clk),
        .rst(reset),
        .data_in(result),
        .start(cmd_valid && !tx_busy),
        .tx(tx),
        .busy(tx_busy)
    );

endmodule