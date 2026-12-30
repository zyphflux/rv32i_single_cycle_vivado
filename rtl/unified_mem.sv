module unified_mem #(
    parameter int WORDS = 256
) (
    input  logic clk,
    input  logic  rst_n,
    input  logic [31:0]addr,       
    input  logic [31:0] wdata,
    input  logic  mem_wr,     
    input  logic mem_read,   
    output logic [31:0] rdata
);
    logic [31:0] mem[0:WORDS-1];

    
    always_comb begin
        if (addr < WORDS)
            rdata = mem[addr];
        else
            rdata= 32'h0000_0000;
    end

    // Synchronous write with reset and bounds guard
    always_ff @(posedge clk) begin
        if (rst_n && mem_wr && (addr < WORDS)) begin
            mem[addr]<= wdata;
        end
    end
endmodule