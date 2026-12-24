module imem #(
    parameter int WORDS=256
)(
    input local [31:0] pc,
    output local [31:0] instr
);
    localparam int addrw=$clog2(WORDS);

    logic [31:0] mem [0:WORDS-1];

    assign instr = mem[pc[addrw+1:2]];
endmodule