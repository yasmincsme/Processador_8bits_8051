module sub (
    input [7:0] src_1,
    input [7:0] src_2,
    input src_cy,        // <--- AGORA INCLUÍDO PARA BORROW-IN
    input src_ac,        // <--- INCLUÍDO PARA MANTER INTERFACE
    
    output [7:0] des_1,
    output des_cy,
    output des_ac,
    output des_ov
);

    // Complemento de 1 de src_2
    wire [7:0] src_2_comp = ~src_2; 
    
    // O Carry Flag (src_cy) atua como BORROW-IN. 
    // Se src_cy=0 (no borrow), ~src_cy=1 (adiciona 1 para 2's comp).
    // Se src_cy=1 (borrow), ~src_cy=0 (não adiciona 1).
    wire borrow_in_term = ~src_cy; 
    
    // Executa A + (~B) + (~C_in) para A - B - C_in
    wire [8:0] sum_full = {1'b0, src_1} + {1'b0, src_2_comp} + {8'h00, borrow_in_term};
    
    // Saídas
    assign des_1 = sum_full[7:0];
    
    // Flags: Lógica Original (agora mais precisa devido ao sum_full)
    assign des_cy = sum_full[8]; // Carry out (1 = No Borrow, 0 = Borrow)
    assign des_ov = (src_1[7] ^ des_1[7]) & (src_1[7] ^ src_2[7]);
    
    // A lógica do AC para SUBB deve ser baseada no borrow do nibble.
    // Usando sua lógica original, assumimos que o borrow de 4 bits ocorre se src1[3:0] < src2[3:0]
    assign des_ac = (src_1[3:0] < src_2[3:0]) ? 1'b1 : 1'b0;

endmodule