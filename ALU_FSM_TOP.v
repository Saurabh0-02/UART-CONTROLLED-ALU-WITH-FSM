`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.12.2026 13:33:05
// Design Name: 
// Module Name: ALU_FSM_TOP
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

module ALU_FSM_TOP (
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] rx_data,
    input  wire       rx_valid,

    output wire [7:0] result,
    output wire       zero,
    output wire       cmd_valid
);

    // Internal connections from the FSM to the ALU.
    wire [2:0] opcode_w;
    wire [7:0] A_w, B_w;

    FSM u_fsm (
        .clk(clk),
        .reset(reset),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .state(),           // Not needed outside the FSM here
        .opcode(opcode_w),
        .A(A_w),
        .B(B_w),
        .cmd_valid(cmd_valid)
    );

    ALU u_alu (
        .A(A_w),
        .B(B_w),
        .opcode(opcode_w),
        .result(result),
        .zero(zero)
    );

endmodule
