`timescale 1ns / 1ps

module tb_da;

    reg [7:0] src_1_tb;
    reg src_cy_tb;
    reg src_ac_tb;

    wire [7:0] des_1_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    da dut (
        .src_1  (src_1_tb),
        .src_cy (src_cy_tb),
        .src_ac (src_ac_tb),
        
        .des_1  (des_1_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        $display("----------------------------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | A_in (Bin)       | C_in | AC_in | A_out (Bin)      | CY_out | AC_out | OV_out | Descricao");
        $display("----------------------------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b00100011; src_cy_tb = 0; src_ac_tb = 0;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Sem ajuste", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b00101010; src_cy_tb = 0; src_ac_tb = 0;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Ajuste Baixo (2A -> 30)", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);
        
        src_1_tb = 8'b00100011; src_cy_tb = 0; src_ac_tb = 1;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Ajuste Baixo (AC=1 -> 29)", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b10100010; src_cy_tb = 0; src_ac_tb = 0;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Ajuste Alto (A2 -> 02, CY=1)", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b00100011; src_cy_tb = 1; src_ac_tb = 0;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Ajuste Alto (CY=1 -> 83)", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b10011010; src_cy_tb = 0; src_ac_tb = 0;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Ajuste Duplo (9A -> 00, CY=1)", 
                 $time, src_1_tb, src_cy_tb, src_ac_tb, des_1_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        #10 $finish;
    end
    
endmodule