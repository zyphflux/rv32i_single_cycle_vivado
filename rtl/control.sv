module control (
    input  logic [31:0] instr,
    
    input  logic eq,         // rs1_data == rs2_data
    input  logic lt_s,       // $signed(rs1_data) < $signed(rs2_data)
    input  logic lt_u,       // rs1_data < rs2_data      
    output logic reg_we,
    output logic  mem_we,
    output logic alu_a_sel,  
    output logic alu_src,   
    output logic [3:0] alu_op,
    output logic [1:0] wb_sel,     
    output logic [1:0] pc_sel     
);
    logic [6:0]opcode= instr[6:0];
    
    logic [2:0]funct3 = instr[14:12];
    logic funct7_5 = instr[30];

   

    
    localparam logic [3:0]
         ALU_ADD =4'b0000,
        ALU_SUB = 4'b0001,
        ALU_AND =4'b0010,
        ALU_OR  = 4'b0011,
        ALU_XOR =4'b0100,
        ALU_SLL=4'b0101,
        ALU_SRL = 4'b0110,
        ALU_SRA= 4'b0111,
        ALU_SLT = 4'b1000,
        ALU_SLTU=4'b1001;

    // RV32I opcodes
    localparam logic [6:0]
        OP_R_TYPE = 7'b0110011,
        OP_I_ALU = 7'b0010011,
        OP_LOAD = 7'b0000011,
        OP_STORE= 7'b0100011,
        OP_BRANCH= 7'b1100011,
        OP_JAL  = 7'b1101111,
        OP_JALR = 7'b1100111,
        OP_LUI  = 7'b0110111,
        OP_AUIPC= 7'b0010111;

    
    logic [1:0] alu_mode;   // 00: ADD (addr/AUIPC), 01: SUB (branch), 10: R-type, 11: I-ALU
    logic       branch_en;
    logic       take_branch;

    always_comb begin
        reg_we = 1'b0;
        mem_we = 1'b0;
        alu_a_sel= 1'b0;
        alu_src= 1'b0;
        wb_sel = 2'b00;
        alu_mode  = 2'b00;
        branch_en = 1'b0;
        pc_sel= 2'b00;

        unique case(opcode) 
        OP_R_TYPE: begin
            reg_we= 1'b1;
            alu_src = 1'b0;
             wb_sel = 2'b00;
            alu_mode = 2'b10;
            end

            OP_I_ALU: begin
            reg_we = 1'b1;
            alu_src= 1'b1;
            wb_sel = 2'b00;
            alu_mode = 2'b11;
            end

            OP_LOAD: begin
                reg_we   = 1'b1;
                alu_src  = 1'b1;
                wb_sel   = 2'b01;
                alu_mode = 2'b00;
            end

            OP_STORE: begin
            mem_we   = 1'b1;
            alu_src  = 1'b1;
            alu_mode = 2'b00;
            end

            OP_BRANCH: begin
                alu_src   = 1'b0;
                alu_mode  = 2'b01;
                branch_en = 1'b1;
                pc_sel    = take_branch ? 2'b01 : 2'b00;
            end

            OP_JAL: begin
                reg_we = 1'b1;
                wb_sel = 2'b10; // pc + 4
                pc_sel = 2'b01; // pc + imm
            end

            OP_JALR: begin
                reg_we   = 1'b1;
                alu_src  = 1'b1;
                wb_sel   = 2'b10; // pc + 4
                alu_mode = 2'b00; // rs1 + imm
                pc_sel   = 2'b10; // (rs1 + imm) & ~1
            end

            OP_LUI: begin
                reg_we = 1'b1;
                wb_sel = 2'b11; // imm_out
            end

            OP_AUIPC: begin
                reg_we    = 1'b1;
                alu_a_sel = 1'b1; // pc
                alu_src   = 1'b1; // imm_out
                wb_sel    = 2'b00; // pc + imm
                alu_mode  = 2'b00;
            end

            default: begin
                
            end
        endcase

    end

    always_comb begin
        take_branch = 1'b0;
        if (branch_en) begin
            unique case (funct3)
                3'b000: take_branch = eq;     // BEQ
                3'b001:take_branch = ~eq;    // BNE
                3'b100: take_branch = lt_s;   // BLT
                3'b101: take_branch = ~lt_s;  // BGE
                3'b110:take_branch = lt_u;   // BLTU
                3'b111: take_branch = ~lt_u;  // BGEU
                default:take_branch = 1'b0;
            endcase
        end
    end

    always_comb begin
        alu_op = ALU_ADD;

        unique case (alu_mode)
            2'b00: alu_op = ALU_ADD; // Loads, stores, JALR, AUIPC
            2'b01: alu_op = ALU_SUB; // Branch compare

            2'b10, // R-type
            2'b11: begin // I-type ALU
                unique case (funct3)
                    3'b000: begin
                        // SUB only exists for R-type when funct7[5] == 1
                        if((alu_mode == 2'b10) && funct7_5)
                            alu_op = ALU_SUB;
                        else
                            alu_op = ALU_ADD;
                    end
                    3'b111: alu_op= ALU_AND;
                    3'b110: alu_op= ALU_OR;
                    3'b100: alu_op = ALU_XOR;
                    3'b001: alu_op = ALU_SLL;
                    3'b101: begin
                        // SRA/SRAI uses funct7[5] (instr[30])
                        alu_op = funct7_5 ? ALU_SRA : ALU_SRL;
                    end
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    default: alu_op = ALU_ADD;
                endcase
            end
            default: alu_op = ALU_ADD;
        endcase
    end

endmodule


