`timescale 1ns / 1ps

module tb_pcuadd;

    reg [7:0] src_1_tb;  
    reg [7:0] src_2_tb;     
    reg [7:0] src_3_tb;     
    reg src_cy_tb;
    reg src_ac_tb;

    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    pcuadd dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .src_3 (src_3_tb),
        .src_cy (src_cy_tb), 
        .src_ac (src_ac_tb), 
        .des_1 (des_1_tb),
        .des_2 (des_2_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );

    initial begin
        src_cy_tb = 0; src_ac_tb = 0;
        
        $display("----------------------------------------------------------------------------------------------------------------------------------");
        $display(" Tempo | PC_in (Hex) | Src_3 (Dec) | PC_out (Hex) | CY | Descricao");
        $display("----------------------------------------------------------------------------------------------------------------------------------");

        src_2_tb = 8'h01; src_1_tb = 8'h00; src_3_tb = 8'd1;
        #10;
        $display("%4dns | %h%h      | %d          | %h%h         | %b | Incremento Simples", 
                 $time, src_2_tb, src_1_tb, src_3_tb, des_2_tb, des_1_tb, des_cy_tb);

        src_2_tb = 8'h00; src_1_tb = 8'hFF; src_3_tb = 8'd1;
        #10;
        $display("%4dns | %h%h      | %d          | %h%h         | %b | Propagacao de Carry (FFh + 1)", 
                 $time, src_2_tb, src_1_tb, src_3_tb, des_2_tb, des_1_tb, des_cy_tb);
                 
        src_2_tb = 8'h12; src_1_tb = 8'hFE; src_3_tb = 8'd3;
        #10;
        $display("%4dns | %h%h      | %d          | %h%h         | %b | Carry e Incremento (+3)", 
                 $time, src_2_tb, src_1_tb, src_3_tb, des_2_tb, des_1_tb, des_cy_tb);
                 
        src_2_tb = 8'hFF; src_1_tb = 8'hFF; src_3_tb = 8'd1;
        #10;
        $display("%4dns | %h%h      | %d          | %h%h         | %b | Reinicio (FFFFh + 1)", 
                 $time, src_2_tb, src_1_tb, src_3_tb, des_2_tb, des_1_tb, des_cy_tb);

        #10 $finish;
    end

endmodule