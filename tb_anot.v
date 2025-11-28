`timescale 1ns / 1ps

module tb_anot;

    reg [7:0] src_1_tb;
    reg [7:0] src_2_tb; 

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    anot dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        src_2_tb = 8'h00; 
        
        $display("-----------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | Src_1 (Bin) | NOT Src_1 (Esperado) | Des_1 (NOT) | Des_2 (00h) | CY | AC | OV | Descricao");
        $display("-----------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b01010101; 
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | 0x55 -> 0xAA", 
                 $time, src_1_tb, ~src_1_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b11111111; 
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | 0xFF -> 0x00", 
                 $time, src_1_tb, ~src_1_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b11110000; 
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | 0xF0 -> 0x0F", 
                 $time, src_1_tb, ~src_1_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        src_1_tb = 8'b00000000; 
        #10;
        $display("%4dns | %b | %b | %b | %b | %b | %b | %b | 0x00 -> 0xFF", 
                 $time, src_1_tb, ~src_1_tb, des_1_tb, des_2_tb, des_cy_tb, des_ac_tb, des_ov_tb);

        #10 $finish;
    end

endmodule
