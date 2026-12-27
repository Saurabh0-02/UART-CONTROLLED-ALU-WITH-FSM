module ALU_TB;

reg [7:0] A_tb, B_tb;
reg [2:0] opcode_tb;
wire [7:0] result_tb;
wire zero_tb;

// Instantiate ALU
ALU dut (
    .A(A_tb),
    .B(B_tb),
    .opcode(opcode_tb),
    .result(result_tb),
    .zero(zero_tb)
);

initial begin
    $monitor("Time=%0t A=%d B=%d opcode=%b result=%d zero=%b",
              $time, A_tb, B_tb, opcode_tb, result_tb, zero_tb);
end

initial begin
// ADD: 5 + 3 = 8
A_tb = 8'd5; B_tb = 8'd3; opcode_tb = 3'b000;
#10;
if (result_tb !== 8'd8 || zero_tb !== 1'b0)
    $display("ADD FAIL: result=%0d zero=%b", result_tb, zero_tb);
else
    $display("ADD PASS");

// SUB: 9 - 4 = 5
A_tb = 8'd9; B_tb = 8'd4; opcode_tb = 3'b001;
#10;
if (result_tb !== 8'd5 || zero_tb !== 1'b0)
    $display("SUB FAIL: result=%0d zero=%b", result_tb, zero_tb);
else
    $display("SUB PASS");
    
// AND: 9&4 = 0
A_tb = 8'd9; B_tb = 8'd4; opcode_tb = 3'b010;
#10;
if (result_tb !== 8'd0 || zero_tb !== 1'b1)
    $display("AND FAIL: result=%0d zero=%b", result_tb, zero_tb);
else
    $display("AND PASS");

// OR: 9|4 = 5
A_tb = 8'd9; B_tb = 8'd4; opcode_tb = 3'b011;
#10;
if (result_tb !== 8'd13 || zero_tb !== 1'b0)
    $display("OR FAIL: result=%0d zero=%b", result_tb, zero_tb);
else
    $display("OR PASS");
    
// XOR: A^B
 A_tb =8'd9; B_tb=8'd4; opcode_tb= 3'b100;
 #10;
 if (result_tb!== 8'd13 || zero_tb !== 1'b0)
    $display ("XOR FAIL: result=%0d zero=%0b" , result_tb, zero_tb);
 else
     $display("XOR PASS");
     
 // NOT: ~A
 A_tb=8'd9; opcode_tb=3'b101;
 #10
 if ( result_tb!==8'd246 || zero_tb!== 1'b0)
     $display("NOT FAIL: result=%0d zero=%1b", result_tb, zero_tb);
 else
     $display("NOT PASS");

    $finish;
end

endmodule