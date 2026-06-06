`timescale 1ns / 1ps

// ============================================================
//  Module  : register_file
//  Stage   : ID (read) / WB (write)
//  Description:
//    32 × 32-bit general-purpose registers.  Register x0 is
//    hardwired to zero — writes to x0 are silently discarded.
//    Reads are asynchronous (combinational); writes are
//    synchronous on the rising clock edge.
// ============================================================

module register_file (
    input         clk,
    input         regwrite,     // write enable from WB stage
    input  [4:0]  rs1,          // source register 1 address (ID stage)
    input  [4:0]  rs2,          // source register 2 address (ID stage)
    input  [4:0]  rd,           // destination register address (WB stage)
    input  [31:0] write_data,   // data to write (WB stage)
    output [31:0] read_data1,   // rs1 value (combinational)
    output [31:0] read_data2    // rs2 value (combinational)
);

reg [31:0] registers [0:31];
integer i;

// Initialise all registers to zero at simulation start
initial begin
    for (i = 0; i < 32; i = i + 1)
        registers[i] = 32'b0;
end

// Asynchronous reads
assign read_data1 = registers[rs1];
assign read_data2 = registers[rs2];

// Synchronous write — x0 is never written
always @(posedge clk) begin
    if (regwrite && (rd != 5'b0))
        registers[rd] <= write_data;
end

endmodule
