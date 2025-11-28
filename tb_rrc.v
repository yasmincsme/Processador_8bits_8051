`timescale 1ns / 1ps

module tb_rrc;

    reg [7:0] src_1_tb;     
    reg [7:0] src_2_tb;    
    reg src_cy_tb;          

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    rrc dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .src_cy (src_cy_tb), 
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb), 
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        src_2_tb = 8'h00; 
        
        $display("--------------------------------------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | Src_1 (A)      | C_in | A_out (Bin)    | C_out (Esperado) | Des_1 (MSB) | Des_1 (LSB) | Descricao");
        $display("--------------------------------------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b01010101; src_cy_tb = 0;
        #10;
        $display("%4dns | %b | %b    | %b | %b              | %b | %b | LSB=1 -> C_out=1", 
                 $time, src_1_tb, src_cy_tb, des_1_tb, des_cy_tb, des_1_tb[7], des_1_tb[0], des_cy_tb, des_1_tb[7], des_1_tb[0]);

        src_1_tb = 8'b10101010; src_cy_tb = 1; 
        #10;
        $display("%4dns | %b | %b    | %b | %b              | %b | %b | C_in=1 -> MSB=1", 
                 $time, src_1_tb, src_cy_tb, des_1_tb, des_cy_tb, des_1_tb[7], des_1_tb[0], des_cy_tb, des_1_tb[7], des_1_tb[0]);

        src_1_tb = 8'b00000001; src_cy_tb = 0; 
        #10;
        $display("%4dns | %b | %b    | %b | %b              | %b | %b | LSB=1 -> C_out=1", 
                 $time, src_1_tb, src_cy_tb, des_1_tb, des_cy_tb, des_1_tb[7], des_1_tb[0], des_cy_tb, des_1_tb[7], des_1_tb[0]);

        src_1_tb = 8'b00000000; src_cy_tb = 1; 
        #10;
        $display("%4dns | %b | %b    | %b | %b              | %b | %b | MSB Fica 1, LSB=0", 
                 $time, src_1_tb, src_cy_tb, des_1_tb, des_cy_tb, des_1_tb[7], des_1_tb[0], des_cy_tb, des_1_tb[7], des_1_tb[0]);

        #10 $finish;
    end

endmodule