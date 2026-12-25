module imm_gen(
    input logic [31:0] instr,
    output logic [31:0] imm_out
);

logic [6:0]opcode= instr[6:0];

always_comb begin
    unique case(opcode)

    // I TYPE ALU IMMEDIATE , LOADS ,JALR
    7'b0010011,
    7'b0000011,
    7'b1100111: begin
        imm_out = {{20{instr[31]}}, instr[31:20]};
end

    // STYPE 
    7'b0100011: begin
        imm_out={{20{instr[31]}},instr[31:25],instr[11:7]};

    end

    // B TYPE lsb is changed to 0

    7'b1100011: begin
       imm_out = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    end

    // U TYPE LUI AND AUIPC
    7'b0110111,
    7'b0010111: begin
        imm_out = {instr[31:12], 12'b0};
    end

    // J TYPE
    7'b1101111: begin
        imm_out={{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};
    end
    
    // R TYPE or any other
    default : begin
        imm_out=32'b0;
    end
    endcase
end
endmodule


