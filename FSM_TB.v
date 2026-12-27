`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.12.2026 12:51:19
// Design Name: 
// Module Name: FSM_TB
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



module FSM_tb;

    reg        clk_tb;
    reg        reset_tb;
    reg  [7:0] rx_data_tb;
    reg        rx_valid_tb;

    wire [2:0] state_tb;
    wire [2:0] opcode_tb;
    wire [7:0] A_tb, B_tb;
    wire       cmd_valid_tb;

    integer errors;

    FSM dut (
        .clk(clk_tb),
        .reset(reset_tb),
        .rx_data(rx_data_tb),
        .rx_valid(rx_valid_tb),
        .state(state_tb),
        .opcode(opcode_tb),
        .A(A_tb),
        .B(B_tb),
        .cmd_valid(cmd_valid_tb)
    );

    initial clk_tb = 1'b0;
    always #5 clk_tb = ~clk_tb;

    // Reuse these steps to send one byte.
    task send_byte;
        input [7:0] data;
        begin
            @(negedge clk_tb);
            rx_data_tb  = data;
            rx_valid_tb = 1'b1;

            @(posedge clk_tb);
            #1;  // Let the FSM's <= assignments update.
            rx_valid_tb = 1'b0;
        end
    endtask

    initial begin
        errors      = 0;
        reset_tb    = 1'b1;
        rx_data_tb  = 8'd0;
        rx_valid_tb = 1'b0;

        repeat (2) @(negedge clk_tb);
        reset_tb = 1'b0;

        send_byte(8'h00);   // ADD opcode
        if (opcode_tb !== 3'b000 || state_tb !== 3'd1 ||
            cmd_valid_tb !== 1'b0) begin
            $display("FAIL: after opcode");
            errors = errors + 1;
        end

        send_byte(8'd7);    // A
        if (A_tb !== 8'd7 || state_tb !== 3'd2 ||
            cmd_valid_tb !== 1'b0) begin
            $display("FAIL: after A");
            errors = errors + 1;
        end

        send_byte(8'd5);    // B
        if (opcode_tb !== 3'b000 || A_tb !== 8'd7 ||
            B_tb !== 8'd5 || state_tb !== 3'd0 ||
            cmd_valid_tb !== 1'b1) begin
            $display("FAIL: after B, command should be ready");
            errors = errors + 1;
        end

        @(posedge clk_tb);
        #1;
        if (cmd_valid_tb !== 1'b0) begin
            $display("FAIL: cmd_valid should last one clock");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("FSM PASS: opcode=000, A=7, B=5");
        else
            $display("FSM FAIL: %0d checks failed", errors);

        $finish;
    end

endmodule