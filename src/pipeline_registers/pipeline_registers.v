`timescale 1ns / 1ps

// ============================================================
//  Pipeline Registers
//  Contains: IF_ID  |  ID_EX  |  EX_MEM  |  MEM_WB
// ============================================================


// ------------------------------------------------------------
//  IF/ID — between Instruction Fetch and Instruction Decode
// ------------------------------------------------------------
module IF_ID (
    input         clk,
    input         reset,
    input         write_enable,   // de-asserted on load-use stall
    input         flush,          // asserted on branch/jump taken
    input  [31:0] pc_in,
    input  [31:0] instr_in,
    output reg [31:0] pc_out,
    output reg [31:0] instr_out
);
always @(posedge clk or posedge reset) begin
    if (reset || flush) begin
        pc_out    <= 32'b0;
        instr_out <= 32'b0;   // NOP (opcode = 0)
    end else if (write_enable) begin
        pc_out    <= pc_in;
        instr_out <= instr_in;
    end
    // write_enable=0 and no flush: register holds its value (stall)
end
endmodule


// ------------------------------------------------------------
//  ID/EX — between Instruction Decode and Execute
// ------------------------------------------------------------
module ID_EX (
    input         clk,
    input         reset,

    // Datapath inputs
    input  [31:0] pc_in,
    input  [31:0] reg_data1_in,
    input  [31:0] reg_data2_in,
    input  [31:0] imm_in,
    input  [4:0]  rs1_in,
    input  [4:0]  rs2_in,
    input  [4:0]  rd_in,
    input  [2:0]  funct3_in,
    input  [6:0]  funct7_in,

    // Control inputs (zeroed on stall or flush to insert NOP)
    input         regwrite_in,
    input         memread_in,
    input         memwrite_in,
    input         branch_in,
    input         jump_in,
    input         jalr_in,
    input         alusrc_in,
    input  [1:0]  ALUOp_in,

    // Datapath outputs
    output reg [31:0] pc_out,
    output reg [31:0] reg_data1_out,
    output reg [31:0] reg_data2_out,
    output reg [31:0] imm_out,
    output reg [4:0]  rs1_out,
    output reg [4:0]  rs2_out,
    output reg [4:0]  rd_out,
    output reg [2:0]  funct3_out,
    output reg [6:0]  funct7_out,

    // Control outputs
    output reg        regwrite_out,
    output reg        memread_out,
    output reg        memwrite_out,
    output reg        branch_out,
    output reg        jump_out,
    output reg        jalr_out,
    output reg        alusrc_out,
    output reg [1:0]  ALUOp_out
);
always @(posedge clk or posedge reset) begin
    if (reset) begin
        {pc_out, reg_data1_out, reg_data2_out, imm_out} <= 0;
        {rs1_out, rs2_out, rd_out}                      <= 0;
        {funct3_out, funct7_out}                        <= 0;
        {regwrite_out, memread_out, memwrite_out}        <= 0;
        {branch_out, jump_out, jalr_out, alusrc_out}    <= 0;
        ALUOp_out                                       <= 0;
    end else begin
        pc_out          <= pc_in;
        reg_data1_out   <= reg_data1_in;
        reg_data2_out   <= reg_data2_in;
        imm_out         <= imm_in;
        rs1_out         <= rs1_in;
        rs2_out         <= rs2_in;
        rd_out          <= rd_in;
        funct3_out      <= funct3_in;
        funct7_out      <= funct7_in;
        regwrite_out    <= regwrite_in;
        memread_out     <= memread_in;
        memwrite_out    <= memwrite_in;
        branch_out      <= branch_in;
        jump_out        <= jump_in;
        jalr_out        <= jalr_in;
        alusrc_out      <= alusrc_in;
        ALUOp_out       <= ALUOp_in;
    end
end
endmodule


// ------------------------------------------------------------
//  EX/MEM — between Execute and Memory Access
// ------------------------------------------------------------
module EX_MEM (
    input         clk,
    input         reset,

    input  [31:0] alu_result_in,
    input  [31:0] reg_data2_in,
    input  [4:0]  rd_in,
    input         regwrite_in,
    input         memread_in,
    input         memwrite_in,

    output reg [31:0] alu_result_out,
    output reg [31:0] reg_data2_out,
    output reg [4:0]  rd_out,
    output reg        regwrite_out,
    output reg        memread_out,
    output reg        memwrite_out
);
always @(posedge clk or posedge reset) begin
    if (reset) begin
        {alu_result_out, reg_data2_out} <= 0;
        rd_out                          <= 0;
        {regwrite_out, memread_out, memwrite_out} <= 0;
    end else begin
        alu_result_out <= alu_result_in;
        reg_data2_out  <= reg_data2_in;
        rd_out         <= rd_in;
        regwrite_out   <= regwrite_in;
        memread_out    <= memread_in;
        memwrite_out   <= memwrite_in;
    end
end
endmodule


// ------------------------------------------------------------
//  MEM/WB — between Memory Access and Write-Back
// ------------------------------------------------------------
module MEM_WB (
    input         clk,
    input         reset,

    input  [31:0] mem_data_in,
    input  [31:0] alu_result_in,
    input  [4:0]  rd_in,
    input         regwrite_in,
    input         memread_in,

    output reg [31:0] mem_data_out,
    output reg [31:0] alu_result_out,
    output reg [4:0]  rd_out,
    output reg        regwrite_out,
    output reg        memread_out
);
always @(posedge clk or posedge reset) begin
    if (reset) begin
        {mem_data_out, alu_result_out} <= 0;
        rd_out                         <= 0;
        {regwrite_out, memread_out}    <= 0;
    end else begin
        mem_data_out   <= mem_data_in;
        alu_result_out <= alu_result_in;
        rd_out         <= rd_in;
        regwrite_out   <= regwrite_in;
        memread_out    <= memread_in;
    end
end
endmodule
