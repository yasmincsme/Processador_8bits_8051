`timescale 1ns / 1ps

module tb_v8051_DEC_module;

    // 1. Declaração de Sinais
    reg [7:0] op_code_in;   // Entrada (O Opcode)
    wire [8:0] op_code_out; // Saída (Sinais de Controle)

    // 2. Instanciação do DUT (Device Under Test)
    v8051_DEC_module DUT (
        .op_code_in(op_code_in),
        .op_code_out(op_code_out)
    );

    // 3. Procedimento de Teste
    initial begin
        $display("--- INICIO DO TESTE DO DECODER 8051 ---");
        $display("Tempo | Opcode | Out(Hex) | 3o Byte? | 2o Byte? | ID Instr");
        $display("-------------------------------------------------------------");

        // Monitoramento para debug visual
        $monitor("%0t   |   %h   |   %h    |    %b     |    %b     | %b", 
                 $time, op_code_in, op_code_out, op_code_out[8], op_code_out[7], op_code_out[6:0]);

        // --- CASO 1: INSTRUÇÃO DE 1 BYTE (NOP) ---
        // Opcode 00h -> Esperado: NOP (ID=1001100), Sem bytes extras
        op_code_in = 8'h00;
        #10; // Espera propagação
        if (op_code_out[8:7] == 2'b00) $display("-> [PASS] NOP: Bytes Corretos");
        else $display("-> [FAIL] NOP: Erro na contagem de bytes");

        // --- CASO 2: INSTRUÇÃO DE 1 BYTE (RLC A) ---
        // Opcode 33h -> Esperado: RLC (ID=1011010), Sem bytes extras
        op_code_in = 8'h33;
        #10;

        // --- CASO 3: INSTRUÇÃO DE 2 BYTES (ADD A, #data) ---
        // Opcode 24h -> Esperado: ADD_4 (ID=0000100), Bit 7 deve ser 1
        op_code_in = 8'h24;
        #10;
        if (op_code_out[7] == 1'b1 && op_code_out[8] == 1'b0) $display("-> [PASS] ADD #data: Flag de 2o Byte ativa");
        else $display("-> [FAIL] ADD #data: Erro nas flags de byte");

        // --- CASO 4: INSTRUÇÃO DE 2 BYTES (SJMP rel) ---
        // Opcode 80h -> Esperado: SJMP, Bit 7 deve ser 1
        op_code_in = 8'h80;
        #10;

        // --- CASO 5: INSTRUÇÃO DE 3 BYTES (ANL direct, #data) ---
        // Opcode 53h -> Esperado: ANL_6, Bit 8 deve ser 1 E Bit 7 deve ser 1
        op_code_in = 8'h53;
        #10;
        if (op_code_out[8] == 1'b1) $display("-> [PASS] ANL 3-Bytes: Flag de 3o Byte ativa");
        else $display("-> [FAIL] ANL 3-Bytes: Erro, nao detectou 3o operando");

        // --- CASO 6: DEFAULT (Opcode Desconhecido) ---
        // Opcode FFh -> Deve se comportar como NOP (conforme seu codigo)
        op_code_in = 8'hFF;
        #10;
        
        $display("-------------------------------------------------------------");
        $display("--- FIM DO TESTE ---");
        $stop;
    end

endmodule