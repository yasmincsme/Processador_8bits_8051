`timescale 1ns / 1ps

module tb_div;

    reg [7:0] src_1_tb;
    reg [7:0] src_2_tb;

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    div dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        $display("--------------------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | Src_1 (A)  | Src_2 (B)  | Quociente (Des_1) | Resto (Des_2) | OV (DivZero) | CY");
        $display("--------------------------------------------------------------------------------------------------------------------------------");

        src_1_tb = 8'b01100100;
        src_2_tb = 8'b00001010;
        #10;
        $display("%4dns | %b   | %b   | %b          | %b      | %b            | %b", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b01100100;
        src_2_tb = 8'b00011110;
        #10;
        $display("%4dns | %b   | %b   | %b          | %b      | %b            | %b", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b00001010;
        src_2_tb = 8'b01100100;
        #10;
        $display("%4dns | %b   | %b   | %b          | %b      | %b            | %b", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_ov_tb, des_cy_tb);

        src_1_tb = 8'b00110010;
        src_2_tb = 8'b00000000;
        #10;
        $display("%4dns | %b   | %b   | %b          | %b      | %b            | %b", 
                 $time, src_1_tb, src_2_tb, des_1_tb, des_2_tb, des_ov_tb, des_cy_tb);

        #10 $finish;
    end

endmodule