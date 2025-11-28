`timescale 1ns / 1ps

module tb_axor;

    reg [7:0] src_1_tb;
    reg [7:0] src_2_tb;

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    axor dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        $display("-----------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | Src_1 (Bin) | Src_2 (Bin) | Des_1 (XOR) | Des_2 (00h) | CY | AC | OV | Descricao");
        $display("-----------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b10101010;
        src_2_tb = 8'b01010101;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | Resultado Maximo (Complemento)", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b11110000;
        src_2_tb = 8'b00000000;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | XOR por Zero", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b00111100;
        src_2_tb = 8'b00111100;
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | XOR de Iguais (Resultado Zero)", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        #10 $finish;
    end

endmodule
