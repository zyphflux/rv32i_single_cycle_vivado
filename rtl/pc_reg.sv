module pc_reg(
    input logic clk,
    input logic rst_n,
    input logic pc_en,
    input logic [31:0]pc_next,
    output logic [31:0]pc
);
always_ff @(posedge clk) begin
    if(!rst_n) 
    pc <= 32'h0000_0000;

    else if (pc_en) begin
        
        pc <= pc_next;
    end

end
    
endmodule