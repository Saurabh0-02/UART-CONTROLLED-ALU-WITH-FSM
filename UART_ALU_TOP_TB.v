`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.12.2026 23:17:45
// Design Name: 
// Module Name: UART_ALU_TOP_TB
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


`timescale 1ns / 1ps

module UART_ALU_TOP_TB;

    reg clk_tb = 0;
    reg reset_tb = 1;
    reg rx_tb = 1;
    wire tx_tb;

    integer errors = 0;
    reg [7:0] received_result;

    localparam BIT_TIME_NS = 104167;

    UART_ALU_TOP dut (
        .clk(clk_tb),
        .reset(reset_tb),
        .rx(rx_tb),
        .tx(tx_tb)
    );

    always #5 clk_tb = ~clk_tb;

    task send_uart_byte;
        input [7:0] data;
        integer j;
        begin
            rx_tb = 0;
            #BIT_TIME_NS;

            for (j = 0; j < 8; j = j + 1) begin
                rx_tb = data[j];
                #BIT_TIME_NS;
            end

            rx_tb = 1;
            #BIT_TIME_NS;
        end
    endtask

    // Send command and receive response in parallel
    task test_operation;
        input [7:0] opcode;
        input [7:0] A;
        input [7:0] B;
        input [7:0] expected;
        integer i;
        begin
            fork
                begin
                    send_uart_byte(opcode);
                    send_uart_byte(A);
                    send_uart_byte(B);
                end

                begin
                    @(negedge tx_tb);
                    #(BIT_TIME_NS/2);

                    if (tx_tb !== 1'b0) begin
                        errors = errors + 1;
                        $display("FAIL: start bit");
                    end

                    for (i = 0; i < 8; i = i + 1) begin
                        #BIT_TIME_NS;
                        received_result[i] = tx_tb;
                    end

                    #BIT_TIME_NS;

                    if (tx_tb !== 1'b1 ||
                        received_result !== expected) begin
                        errors = errors + 1;
                        $display("FAIL: opcode=%h, expected=%d, got=%d",
                            opcode, expected, received_result);
                    end else begin
                        $display("PASS: opcode=%h, A=%d, B=%d, result=%d",
                            opcode, A, B, received_result);
                    end

                    // Allow stop bit to finish
                    #BIT_TIME_NS;
                end
            join
        end
    endtask

    initial begin
        #20;
        reset_tb = 0;
        #100;

        test_operation(8'h00, 8'd7, 8'd5, 8'd12);  // ADD
        test_operation(8'h01, 8'd7, 8'd5, 8'd2);   // SUB
        test_operation(8'h02, 8'd9, 8'd4, 8'd0);   // AND
        test_operation(8'h03, 8'd9, 8'd4, 8'd13);  // OR
        test_operation(8'h04, 8'd9, 8'd4, 8'd13);  // XOR
        test_operation(8'h05, 8'd9, 8'd0, 8'd246); // NOT A

        if (errors == 0)
            $display("UART ALU: ALL 6 OPERATIONS PASSED");
        else
            $display("UART ALU: FAIL, errors=%d", errors);

        $finish;
    end

    initial begin
        #30000000;
        $display("UART ALU FAIL: timeout");
        $finish;
    end

endmodule