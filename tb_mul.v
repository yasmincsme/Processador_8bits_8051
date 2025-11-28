`timescale 1ns / 1ps

module tb_mul;

    reg [7:0] src_1_tb;
    reg [7:0] src_2_tb;

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    mul dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        $display("----------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | Src_1    | Src_2    | Mult (Dec) | Des_2 (Hi) | Des_1 (Lo) | OV (Res>255) | CY (Zero)");
        $display("----------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b00001010;
        src_2_tb = 8'b00010100;
        #10;
        $display("%4dns | %b | %b | %5d      | %b   | %b   | %b            | %b", 
                 $time, src_1_tb, src_2_tb, src_1_tb * src_2_tb, des_2_tb, des_1_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b00110010;
        src_2_tb = 8'b00001010;
        #10;
        $display("%4dns | %b | %b | %5d      | %b   | %b   | %b            | %b", 
                 $time, src_1_tb, src_2_tb, src_1_tb * src_2_tb, des_2_tb, des_1_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b11111111;
        src_2_tb = 8'b11111111;
        #10;
        $display("%4dns | %b | %b | %5d      | %b   | %b   | %b            | %b", 
                 $time, src_1_tb, src_2_tb, src_1_tb * src_2_tb, des_2_tb, des_1_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b01111011;
        src_2_tb = 8'b00000000;
        #10;
        $display("%4dns | %b | %b | %5d      | %b   | %b   | %b            | %b", 
                 $time, src_1_tb, src_2_tb, src_1_tb * src_2_tb, des_2_tb, des_1_tb, des_ov_tb, des_cy_tb);

        #10 $finish;
    end

endmodule