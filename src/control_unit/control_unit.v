`timescale 1ns / 1ps

// ============================================================
//  Module  : control_unit
//  Stage   : ID (Instruction Decode)
//  Description:
//    Decodes the 7-bit opcode and generates all control signals
//    needed by the datapath.  Pure combinational logic.
// ============================================================

module control_unit (
    input      [6:0] opcode,

    // Register / memory controls
    output reg       regwrite,   // write result to register file
    output reg       alusrc,     // 0 = register, 1 = immediate
    output reg       memread,    // enable data memory read
    output reg       memwrite,   // enable data memory write

    // Branch / jump controls
    output reg       branch,     // instruction is a conditional branch
    output reg       jump,       // instruction is JAL
    output reg       jalr,       // instruction is JALR

    // Upper-immediate controls (decoded but not yet wired in EX)
    output reg       lui,
    output reg       auipc,

    // ALU operation class
    output reg [1:0] ALUOp       // 00=add, 01=sub(branch), 10=funct-decode
);

always @(*) begin
    case (opcode)
        // R-type
        7'b0110011: begin
            regwrite=1; alusrc=0; memread=0; memwrite=0;
            branch=0; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b10;
        end
        // I-type ALU (ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU)
        7'b0010011: begin
            regwrite=1; alusrc=1; memread=0; memwrite=0;
            branch=0; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b10;
        end
        // Load (LW)
        7'b0000011: begin
            regwrite=1; alusrc=1; memread=1; memwrite=0;
            branch=0; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b00;
        end
        // Store (SW)
        7'b0100011: begin
            regwrite=0; alusrc=1; memread=0; memwrite=1;
            branch=0; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b00;
        end
        // Branch (BEQ, BNE)
        7'b1100011: begin
            regwrite=0; alusrc=0; memread=0; memwrite=0;
            branch=1; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b01;
        end
        // JAL
        7'b1101111: begin
            regwrite=1; alusrc=0; memread=0; memwrite=0;
            branch=0; jump=1; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b00;
        end
        // JALR
        7'b1100111: begin
            regwrite=1; alusrc=1; memread=0; memwrite=0;
            branch=0; jump=0; jalr=1; lui=0; auipc=0;
            ALUOp = 2'b00;
        end
        // LUI
        7'b0110111: begin
            regwrite=1; alusrc=1; memread=0; memwrite=0;
            branch=0; jump=0; jalr=0; lui=1; auipc=0;
            ALUOp = 2'b00;
        end
        // AUIPC
        7'b0010111: begin
            regwrite=1; alusrc=1; memread=0; memwrite=0;
            branch=0; jump=0; jalr=0; lui=0; auipc=1;
            ALUOp = 2'b00;
        end
        // Default / NOP
        default: begin
            regwrite=0; alusrc=0; memread=0; memwrite=0;
            branch=0; jump=0; jalr=0; lui=0; auipc=0;
            ALUOp = 2'b00;
        end
    endcase
end

endmodule
