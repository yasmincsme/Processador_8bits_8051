`timescale 1ns / 1ps

module tb_pcsadd;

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

    pcsadd dut (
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
        $display(" Tempo | PC_in (Hex) | Offset (Dec) | Offset (Hex) | PC_out (Hex) | Descricao");
        $display("----------------------------------------------------------------------------------------------------------------------------------");

        
        src_2_tb = 8'h01; src_1_tb = 8'h00; src_3_tb = 8'h20;
        #10;
        $display("%4dns | %h%h      | %d           | %h           | %h%h         | Salto Positivo", 
                 $time, src_2_tb, src_1_tb, $signed(src_3_tb), src_3_tb, des_2_tb, des_1_tb);

       
        src_2_tb = 8'h01; src_1_tb = 8'h20; src_3_tb = 8'hF0; 
        #10;
        $display("%4dns | %h%h      | %d           | %h           | %h%h         | Salto Negativo", 
                 $time, src_2_tb, src_1_tb, $signed(src_3_tb), src_3_tb, des_2_tb, des_1_tb);
                 
        
        src_2_tb = 8'h01; src_1_tb = 8'h02; src_3_tb = 8'hFB; 
        #10;
        $display("%4dns | %h%h      | %d           | %h           | %h%h         | Salto Negativo", 
                 $time, src_2_tb, src_1_tb, $signed(src_3_tb), src_3_tb, des_2_tb, des_1_tb);
                 
        src_2_tb = 8'h00; src_1_tb = 8'h00; src_3_tb = 8'h7F; 
        #10;
        $display("%4dns | %h%h      | %d           | %h           | %h%h         | Salto Maximo Positivo", 
                 $time, src_2_tb, src_1_tb, $signed(src_3_tb), src_3_tb, des_2_tb, des_1_tb);

        #10 $finish;
    end

endmodule