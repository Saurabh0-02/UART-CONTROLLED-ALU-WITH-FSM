`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.12.2026 13:40:38
// Design Name: 
// Module Name: ALU_FSM_TOP_TB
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

module ALU_FSM_TOP_TB;

    reg        clk_tb, reset_tb, rx_valid_tb;
    reg  [7:0] rx_data_tb;

    wire [7:0] result_tb;
    wire       zero_tb, cmd_valid_tb;

    ALU_FSM_TOP dut (
        .clk(clk_tb),
        .reset(reset_tb),
        .rx_data(rx_data_tb),
        .rx_valid(rx_valid_tb),
        .result(result_tb),
        .zero(zero_tb),
        .cmd_valid(cmd_valid_tb)
    );

    initial clk_tb = 1'b0;
    always #5 clk_tb = ~clk_tb;

    task send_byte;
        input [7:0] data;
        begin
            @(negedge clk_tb);
            rx_data_tb  = data;
            rx_valid_tb = 1'b1;

            @(posedge clk_tb);
            #1;
            rx_valid_tb = 1'b0;
        end
    endtask

    initial begin
        reset_tb    = 1'b1;
        rx_data_tb  = 8'd0;
        rx_valid_tb = 1'b0;

        repeat (2) @(negedge clk_tb);
        reset_tb = 1'b0;

        send_byte(8'h00);  // ADD opcode
        if (cmd_valid_tb !== 1'b0) begin
            $display("FAIL: cmd_valid high after opcode");
            $finish;
        end

        send_byte(8'd7);   // A
        if (cmd_valid_tb !== 1'b0) begin
            $display("FAIL: cmd_valid high after A");
            $finish;
        end

        send_byte(8'd5);   // B; now 7 + 5 should be 12
        if (cmd_valid_tb !== 1'b1 ||
            result_tb    !== 8'd12 ||
            zero_tb      !== 1'b0) begin
            $display("FAIL: valid=%b result=%0d zero=%b",
                     cmd_valid_tb, result_tb, zero_tb);
            $finish;
        end

        @(posedge clk_tb);
        #1;
        if (cmd_valid_tb !== 1'b0)
            $display("FAIL: cmd_valid stayed high");
        else
            $display("ALU + FSM PASS: 7 + 5 = 12");

        $finish;
    end

endmodule