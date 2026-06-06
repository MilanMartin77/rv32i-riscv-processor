`timescale 1ns / 1ps

// ============================================================
//  Module  : data_memory
//  Stage   : MEM (Memory Access)
//  Description:
//    256 × 32-bit word-addressed data RAM.
//    Writes are synchronous (rising clock edge).
//    Reads are asynchronous (combinational).
//    Both operations are guarded against X-valued addresses.
// ============================================================

module data_memory (
    input         clk,
    input         memread,       // enable read  (from EX/MEM register)
    input         memwrite,      // enable write (from EX/MEM register)
    input  [31:0] addr,          // byte address (from ALU result)
    input  [31:0] write_data,    // data to store (forwarded rs2)
    output reg [31:0] read_data  // data loaded
);

reg [31:0] memory [0:255];
integer i;

initial begin
    for (i = 0; i < 256; i = i + 1)
        memory[i] = 32'b0;
end

// Synchronous write
always @(posedge clk) begin
    if (memwrite && (^addr !== 1'bx))
        memory[addr[9:2]] <= write_data;
end

// Asynchronous read
always @(*) begin
    if (memread && (^addr !== 1'bx))
        read_data = memory[addr[9:2]];
    else
        read_data = 32'b0;
end

endmodule
