`timescale 1ns / 1ps

// ============================================================
//  cpu_top — RV32I 5-Stage Pipelined Processor (Top Level)
//
//  Instantiates all pipeline stages and connects them.
//  Each submodule lives in its own subdirectory under src/.
//
//  Pipeline:  IF → ID → EX → MEM → WB
//
//  Hazard handling:
//    • Load-use stall     : hazard_detection  (1-cycle stall)
//    • Data forwarding    : forwarding_unit   (EX/MEM and MEM/WB)
//    • Branch/jump flush  : resolved in EX; 2 bubbles flushed
// ============================================================

module cpu_top (
    input clk,
    input reset
);

// ============================================================
// IF STAGE
// ============================================================
wire [31:0] pc;
wire [31:0] next_pc;
wire [31:0] instruction;
wire [31:0] pc_plus4;
assign pc_plus4 = pc + 4;

wire stall;
wire flush;

pc PC (
    .clk     (clk),
    .reset   (reset),
    .next_pc (next_pc),
    .pc      (pc)
);

instruction_memory IM (
    .addr  (pc),
    .instr (instruction)
);

// ============================================================
// IF/ID PIPELINE REGISTER
// ============================================================
wire [31:0] IFID_pc;
wire [31:0] IFID_instr;

IF_ID IF_ID_REG (
    .clk          (clk),
    .reset        (reset),
    .write_enable (~stall),
    .flush        (flush),
    .pc_in        (pc),
    .instr_in     (instruction),
    .pc_out       (IFID_pc),
    .instr_out    (IFID_instr)
);

// ============================================================
// ID STAGE — decode fields
// ============================================================
wire [4:0] rs1    = IFID_instr[19:15];
wire [4:0] rs2    = IFID_instr[24:20];
wire [4:0] rd     = IFID_instr[11:7];
wire [2:0] funct3 = IFID_instr[14:12];
wire [6:0] funct7 = IFID_instr[31:25];

wire [31:0] reg_data1, reg_data2;
wire        regwrite, alusrc, memread, memwrite, branch, jump, jalr;
wire [1:0]  ALUOp;

control_unit CU (
    .opcode   (IFID_instr[6:0]),
    .regwrite (regwrite),
    .alusrc   (alusrc),
    .memread  (memread),
    .memwrite (memwrite),
    .branch   (branch),
    .jump     (jump),
    .jalr     (jalr),
    .lui      (),        // decoded but not yet used in EX
    .auipc    (),
    .ALUOp    (ALUOp)
);

wire [31:0] imm;
immediate_generator IG (
    .instr (IFID_instr),
    .imm   (imm)
);

// ============================================================
// HAZARD DETECTION UNIT
// ============================================================
hazard_detection HDU (
    .IDEX_memread (IDEX_memread),
    .IDEX_rd      (IDEX_rd),
    .IFID_rs1     (rs1),
    .IFID_rs2     (rs2),
    .stall        (stall)
);

// ============================================================
// REGISTER FILE  (read in ID, written in WB)
// ============================================================
wire        WB_regwrite;
wire [4:0]  WB_rd;
wire [31:0] write_back_data;

register_file RF (
    .clk        (clk),
    .regwrite   (WB_regwrite),
    .rs1        (rs1),
    .rs2        (rs2),
    .rd         (WB_rd),
    .write_data (write_back_data),
    .read_data1 (reg_data1),
    .read_data2 (reg_data2)
);

// ============================================================
// ID/EX PIPELINE REGISTER
// ============================================================
wire [31:0] IDEX_pc, IDEX_reg_data1, IDEX_reg_data2, IDEX_imm;
wire [4:0]  IDEX_rs1, IDEX_rs2, IDEX_rd;
wire [2:0]  IDEX_funct3;
wire [6:0]  IDEX_funct7;
wire        IDEX_regwrite, IDEX_memread, IDEX_memwrite;
wire        IDEX_branch, IDEX_jump, IDEX_jalr, IDEX_alusrc;
wire [1:0]  IDEX_ALUOp;

// Control signals are zeroed here to inject a NOP bubble on stall or flush
ID_EX ID_EX_REG (
    .clk           (clk),
    .reset         (reset),
    .pc_in         (IFID_pc),
    .reg_data1_in  (reg_data1),
    .reg_data2_in  (reg_data2),
    .imm_in        (imm),
    .rs1_in        (rs1),
    .rs2_in        (rs2),
    .rd_in         (rd),
    .funct3_in     (funct3),
    .funct7_in     (funct7),
    .regwrite_in   ((stall | flush) ? 1'b0 : regwrite),
    .memread_in    ((stall | flush) ? 1'b0 : memread),
    .memwrite_in   ((stall | flush) ? 1'b0 : memwrite),
    .branch_in     ((stall | flush) ? 1'b0 : branch),
    .jump_in       ((stall | flush) ? 1'b0 : jump),
    .jalr_in       ((stall | flush) ? 1'b0 : jalr),
    .alusrc_in     ((stall | flush) ? 1'b0 : alusrc),
    .ALUOp_in      (ALUOp),
    .pc_out        (IDEX_pc),
    .reg_data1_out (IDEX_reg_data1),
    .reg_data2_out (IDEX_reg_data2),
    .imm_out       (IDEX_imm),
    .rs1_out       (IDEX_rs1),
    .rs2_out       (IDEX_rs2),
    .rd_out        (IDEX_rd),
    .funct3_out    (IDEX_funct3),
    .funct7_out    (IDEX_funct7),
    .regwrite_out  (IDEX_regwrite),
    .memread_out   (IDEX_memread),
    .memwrite_out  (IDEX_memwrite),
    .branch_out    (IDEX_branch),
    .jump_out      (IDEX_jump),
    .jalr_out      (IDEX_jalr),
    .alusrc_out    (IDEX_alusrc),
    .ALUOp_out     (IDEX_ALUOp)
);

// ============================================================
// FORWARDING UNIT
// ============================================================
wire [1:0] forwardA, forwardB;

forwarding_unit FU (
    .EXMEM_regwrite (EXMEM_regwrite),
    .MEMWB_regwrite (WB_regwrite),
    .EXMEM_rd       (EXMEM_rd),
    .MEMWB_rd       (WB_rd),
    .IDEX_rs1       (IDEX_rs1),
    .IDEX_rs2       (IDEX_rs2),
    .forwardA       (forwardA),
    .forwardB       (forwardB)
);

// ============================================================
// EX STAGE — operand selection MUXes
// ============================================================
wire [31:0] ALU_inputA =
    (forwardA == 2'b10) ? EXMEM_alu_result :
    (forwardA == 2'b01) ? write_back_data  :
    IDEX_reg_data1;

wire [31:0] forwarded_B =
    (forwardB == 2'b10) ? EXMEM_alu_result :
    (forwardB == 2'b01) ? write_back_data  :
    IDEX_reg_data2;

wire [31:0] ALU_inputB = IDEX_alusrc ? IDEX_imm : forwarded_B;

wire [3:0]  alu_control_signal;
wire [31:0] alu_result;

alu_control ALUCTRL (
    .ALUOp       (IDEX_ALUOp),
    .funct3      (IDEX_funct3),
    .funct7      (IDEX_funct7),
    .alu_control (alu_control_signal)
);

alu ALU (
    .a           (ALU_inputA),
    .b           (ALU_inputB),
    .alu_control (alu_control_signal),
    .result      (alu_result)
);

// ============================================================
// BRANCH / JUMP RESOLUTION  (decided in EX stage)
// ============================================================
wire branch_taken =
    IDEX_branch && (
        (IDEX_funct3 == 3'b000 && ALU_inputA == forwarded_B) ||  // BEQ
        (IDEX_funct3 == 3'b001 && ALU_inputA != forwarded_B)     // BNE
    );

wire [31:0] branch_target = IDEX_pc + IDEX_imm;
wire [31:0] jump_target   = IDEX_pc + IDEX_imm;
wire [31:0] jalr_target   = (ALU_inputA + IDEX_imm) & 32'hFFFF_FFFE;

wire take_branch = branch_taken;
wire take_jump   = IDEX_jump;
wire take_jalr   = IDEX_jalr;

assign flush = take_branch | take_jump | take_jalr;

// ============================================================
// EX/MEM PIPELINE REGISTER
// ============================================================
wire [31:0] EXMEM_alu_result, EXMEM_reg_data2;
wire [4:0]  EXMEM_rd;
wire        EXMEM_regwrite, EXMEM_memread, EXMEM_memwrite;

EX_MEM EX_MEM_REG (
    .clk            (clk),
    .reset          (reset),
    .alu_result_in  (alu_result),
    .reg_data2_in   (forwarded_B),
    .rd_in          (IDEX_rd),
    .regwrite_in    (IDEX_regwrite),
    .memread_in     (IDEX_memread),
    .memwrite_in    (IDEX_memwrite),
    .alu_result_out (EXMEM_alu_result),
    .reg_data2_out  (EXMEM_reg_data2),
    .rd_out         (EXMEM_rd),
    .regwrite_out   (EXMEM_regwrite),
    .memread_out    (EXMEM_memread),
    .memwrite_out   (EXMEM_memwrite)
);

// ============================================================
// MEM STAGE — Data Memory
// ============================================================
wire [31:0] mem_data;

data_memory DM (
    .clk        (clk),
    .memread    (EXMEM_memread),
    .memwrite   (EXMEM_memwrite),
    .addr       (EXMEM_alu_result),
    .write_data (EXMEM_reg_data2),
    .read_data  (mem_data)
);

// ============================================================
// MEM/WB PIPELINE REGISTER
// ============================================================
wire [31:0] MEMWB_mem_data, MEMWB_alu_result;
wire        MEMWB_memread;

MEM_WB MEM_WB_REG (
    .clk           (clk),
    .reset         (reset),
    .mem_data_in   (mem_data),
    .alu_result_in (EXMEM_alu_result),
    .rd_in         (EXMEM_rd),
    .regwrite_in   (EXMEM_regwrite),
    .memread_in    (EXMEM_memread),
    .mem_data_out  (MEMWB_mem_data),
    .alu_result_out(MEMWB_alu_result),
    .rd_out        (WB_rd),
    .regwrite_out  (WB_regwrite),
    .memread_out   (MEMWB_memread)
);

// ============================================================
// WB STAGE — Write-Back MUX
// ============================================================
assign write_back_data =
    MEMWB_memread              ? MEMWB_mem_data    :   // LW
    (IDEX_jump | IDEX_jalr)    ? pc_plus4          :   // JAL / JALR return addr
    MEMWB_alu_result;                                   // R/I-type

// ============================================================
// NEXT PC SELECT MUX
// ============================================================
assign next_pc =
    stall        ? pc            :
    take_branch  ? branch_target :
    take_jump    ? jump_target   :
    take_jalr    ? jalr_target   :
    pc_plus4;

endmodule
