`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.03.2026 12:47:56
// Design Name: 
// Module Name: FSM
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

module FSM (
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] rx_data,
    input  wire       rx_valid,

    output reg  [2:0] state,
    output reg  [2:0] opcode,
    output reg  [7:0] A,
    output reg  [7:0] B,
    output reg        cmd_valid
);

    localparam [2:0] WAIT_OP = 3'd0,
                     WAIT_A  = 3'd1,
                     WAIT_B  = 3'd2;

    reg [2:0] next_state;

    // Block 1: Update state and save received data on the clock edge.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state     <= WAIT_OP;
            opcode    <= 3'd0;
            A         <= 8'd0;
            B         <= 8'd0;
            cmd_valid <= 1'b0;
        end 
        else begin
            state     <= next_state;
            cmd_valid <= 1'b0;

            if (rx_valid) begin
                case (state)
                    WAIT_OP: opcode <= rx_data[2:0];
                    WAIT_A:  A      <= rx_data;
                    WAIT_B: begin
                        B         <= rx_data;
                        cmd_valid <= 1'b1;
                    end
                    default: begin end
                endcase
            end
        end
    end

    // Block 2: Decide the next state
    always @(*) begin
        case (state)
            WAIT_OP: next_state = rx_valid ? WAIT_A  : WAIT_OP;
            WAIT_A:  next_state = rx_valid ? WAIT_B  : WAIT_A;
            WAIT_B:  next_state = rx_valid ? WAIT_OP : WAIT_B;
            default: next_state = WAIT_OP;
        endcase
    end

endmodule