`timescale 1ns / 1ps

module tb_v8051_ALU_module;

    // Entradas do Módulo ALU
    reg [3:0] alu_op_code_tb;
    reg [7:0] src_1_tb;
    reg [7:0] src_2_tb;
    reg [7:0] src_3_tb;
    reg src_cy_tb;
    reg src_ac_tb;

    // Saídas do Módulo ALU
    wire [7:0] des_1_tb;
    wire [7:0] des_2_tb;
    wire des_cy_tb;
    wire des_ac_tb;
    wire des_ov_tb;

    // Instanciação da ALU Integrada (DUT)
    v8051_ALU_module dut (
        .alu_op_code (alu_op_code_tb),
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
        $display("--------------------------------------------------------------------------------------------------------------------------------");
        $display(" Módulo | Op_Code | Src1 | Src2 | Src3 | C_in | A_out | B_out | C_out | Descricao");
        $display("--------------------------------------------------------------------------------------------------------------------------------");

        // Inicialização de segurança
        src_cy_tb = 0; src_ac_tb = 0; src_3_tb = 0;
        
        // --- 0x01: ADD (Teste de Overflow) ---
        alu_op_code_tb = 4'b0001; // ADD
        src_1_tb = 8'h50; // 80 dec
        src_2_tb = 8'h50; // 80 dec
        #10;
        $display(" ADD    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | OV: %b (80+80=160 -> Neg)", 
                 alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb, des_ov_tb);

        // --- 0x02: SUB (Teste de Borrow) ---
        alu_op_code_tb = 4'b0010; // SUB
        src_1_tb = 8'h10; // 16 dec
        src_2_tb = 8'h20; // 32 dec
        src_cy_tb = 1;    // Borrow-in ativo
        #10;
        $display(" SUB    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | CY: %b (Borrow Out = 0)", 
                 alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb, des_cy_tb);
        src_cy_tb = 0; // Reset para o próximo teste

        // --- 0x03: MUL (Teste de Overflow/Split) ---
        alu_op_code_tb = 4'b0011; // MUL
        src_1_tb = 8'h32; // 50 dec
        src_2_tb = 8'h0A; // 10 dec
        #10;
        $display(" MUL    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | OV: %b (500 > 255)", 
                 alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb, des_ov_tb);

        // --- 0x04: DIV (Teste de Divisão por Zero) ---
        alu_op_code_tb = 4'b0100; // DIV
        src_1_tb = 8'hFF;
        src_2_tb = 8'h00; // Divisor Zero
        #10;
        $display(" DIV    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | OV: %b (Zero Div)", 
                 alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb, des_ov_tb);

        // --- 0x07: AND (Teste Lógico) ---
        alu_op_code_tb = 4'b0111; // AND
        src_1_tb = 8'hF0;
        src_2_tb = 8'hAA;
        #10;
        $display(" AND    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | Flags: %b (Limpos)", 
                 alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb, des_ov_tb);

        // --- 0x0B: RLC (Rotate Left through Carry) ---
        alu_op_code_tb = 4'b1011; // RLC
        src_1_tb = 8'hAA;
        src_cy_tb = 1; // C_in = 1
        #10;
        $display(" RLC    | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | RLC: C_in->LSB/MSB->C_out", 
                 $time, alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb);
        src_cy_tb = 0; // Reset para o próximo teste

        // --- 0x0E: PCSADD (PC Signed Jump) ---
        alu_op_code_tb = 4'b1110; // PCSADD
        src_1_tb = 8'h02; // PC Low
        src_2_tb = 8'h01; // PC High (PC = 0102h)
        src_3_tb = 8'hFB; // Offset Signed (-5 dec)
        #10;
        $display(" PCSADD | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | PC: 0102h - 5 = 00FDh", 
                 $time, alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb);

        // --- 0x0F: PCUADD (PC Unsigned Add) ---
        alu_op_code_tb = 4'b1111; // PCUADD
        src_1_tb = 8'hFF; // PC Low
        src_2_tb = 8'h00; // PC High (PC = 00FFh)
        src_3_tb = 8'h01; // Offset Unsigned (+1)
        #10;
        $display(" PCUADD | 0x%h    | %h   | %h   | %h   | %b    | %h    | %h    | %b    | PC: 00FFh + 1 = 0100h", 
                 $time, alu_op_code_tb, src_1_tb, src_2_tb, src_3_tb, src_cy_tb, des_1_tb, des_2_tb, des_cy_tb);


        #10 $finish;
    end
endmodule
