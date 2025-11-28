module anot (
    input [7:0] src_1,
    input [7:0] src_2, // Segundo operando
    
    output [7:0] des_1, // Resultado (NOT src_1)
    output [7:0] des_2, // Saída não utilizada (00h)
    output des_cy,      // Carry Flag (0)
    output des_ac,      // Auxiliary Carry (0)
    output des_ov       // Overflow Flag (0)
);

    assign des_1 = ~src_1;
    
    assign des_2 = 8'h00; 
    assign des_cy = 1'b0; 
    assign des_ac = 1'b0;
    assign des_ov = 1'b0;

endmodule
