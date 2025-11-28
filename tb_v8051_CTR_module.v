`timescale 1ns / 1ps

module tb_v8051_CTR_module;

    // --- 1. Sinais do DUT (Device Under Test) ---
    reg clk;
    reg rst;

    // Entradas (Simulando respostas do sistema)
    reg [7:0] rom_data;
    reg [7:0] ram_data_out;
    reg ram_bit_data_out;
    reg [8:0] dec_op_in;
    
    reg [7:0] alu_des_1;
    reg [7:0] alu_des_2;
    reg alu_des_cy, alu_des_ac, alu_des_ov;

    // Saídas (Monitorando comandos do controlador)
    wire [11:0] rom_addr;
    wire rom_rd;
    wire [7:0] ram_addr;
    wire [7:0] ram_data_in;
    wire ram_bit_data_in;
    wire ram_wr;
    wire ram_rd;
    wire is_bit_addr;
    wire [3:0] alu_op_code;
    wire [7:0] alu_src_1, alu_src_2, alu_src_3;
    wire alu_src_cy, alu_src_ac;
    wire [7:0] dec_op_out;

    // --- 2. Instanciação do Controlador ---
    v8051_CTR_module DUT (
        .clk(clk), .rst(rst),
        .rom_data(rom_data),
        .ram_data_out(ram_data_out),
        .ram_bit_data_out(ram_bit_data_out),
        .dec_op_in(dec_op_in),
        .alu_des_1(alu_des_1), .alu_des_2(alu_des_2),
        .alu_des_cy(alu_des_cy), .alu_des_ac(alu_des_ac), .alu_des_ov(alu_des_ov),
        .rom_addr(rom_addr), .rom_rd(rom_rd),
        .ram_addr(ram_addr), .ram_data_in(ram_data_in),
        .ram_bit_data_in(ram_bit_data_in),
        .ram_wr(ram_wr), .ram_rd(ram_rd),
        .is_bit_addr(is_bit_addr),
        .alu_op_code(alu_op_code),
        .alu_src_1(alu_src_1), .alu_src_2(alu_src_2), .alu_src_3(alu_src_3),
        .alu_src_cy(alu_src_cy), .alu_src_ac(alu_src_ac),
        .dec_op_out(dec_op_out)
    );

    // --- 3. Geração de Clock (50MHz) ---
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    // --- 4. Lógica de "Mocking" (Simulando Hardware Externo) ---
    
    // MOCK DA ALU (Simula PCUADD para incrementar o PC)
    always @(posedge clk) begin
        // Se o controlador pedir PCUADD (1111), calculamos a soma e devolvemos
        if (alu_op_code == 4'b1111) begin
            {alu_des_2, alu_des_1} <= {alu_src_2, alu_src_1} + alu_src_3;
        end else begin
            // Para outros casos, zera ou mantém (simplificado)
            alu_des_1 <= 8'h00; alu_des_2 <= 8'h00;
        end
    end

    // MOCK DA ROM (Fornece instruções falsas)
    always @(posedge clk) begin
        if (rom_rd) begin
            // Se o PC for 0, entrega NOP (00h). Se for 1, entrega ADD (24h)
            if (rom_addr == 12'h000) rom_data <= 8'h00; // NOP
            else if (rom_addr == 12'h001) rom_data <= 8'h24; // ADD A, #data
            else rom_data <= 8'h00; // Default NOP
        end
    end

    // MOCK DO DECODER (Responde ao Opcode enviado pelo controller)
    always @(*) begin
        // Decodificação simples baseada no que o Controller enviou (dec_op_out)
        case (dec_op_out)
            8'h00: dec_op_in = 9'b0_0_1001100; // NOP (ID NOP)
            8'h24: dec_op_in = 9'b0_1_0000100; // ADD (Tem 2 bytes, ID ADD)
            default: dec_op_in = 9'b0_0_1001100; // NOP Default
        endcase
    end

    // --- 5. Procedimento de Teste ---
    initial begin
        $display("--- INICIO SIMULACAO CONTROLADOR 8051 ---");
        
        // Inicialização
        rst = 1;
        ram_data_out = 0;
        
        // Aguarda Reset
        repeat(5) @(posedge clk);
        rst = 0;
        $display("[%0t] Reset Liberado. Iniciando CS_0 (Reset Cycle)...", $time);

        // O Controlador deve passar 6 ciclos (ES_0 a ES_5) inicializando a RAM
        // Vamos esperar ele chegar no estado de Fetch (CS_2)
        // Nota: Como não temos acesso direto aos estados internos aqui,
        // observamos as saídas. Quando 'rom_rd' for 1, estamos em Fetch.
        
        wait(rom_rd == 1);
        $display("[%0t] Controlador entrou em CS_2 (Fetch). Lendo ROM[%h]", $time, rom_addr);

        // Ciclo de Fetch (Lendo NOP no endereço 0)
        repeat(8) @(posedge clk); // Espera o Fetch terminar (8 ciclos)
        
        // Agora deve estar executando NOP (CS_3) e voltando para Fetch
        wait(rom_rd == 1);
        $display("[%0t] Controlador voltou para CS_2. Agora PC deve ser 1.", $time);
        
        // Verifica se o PC incrementou (Mock da ALU funcionou?)
        if (rom_addr == 12'h001) $display("-> [PASS] PC Incrementou corretamente para 001h");
        else $display("-> [FAIL] PC Incorreto: %h", rom_addr);

        $display("--- FIM DO TESTE PRELIMINAR ---");
        $stop;
    end

endmodule