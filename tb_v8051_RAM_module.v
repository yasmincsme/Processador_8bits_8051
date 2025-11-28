`timescale 1ns / 1ps

module tb_v8051_RAM_module;

    reg clk;
    reg rst;
    reg [7:0] ram_addr;
    reg [7:0] ram_data_in;
    reg in_bit_data;
    reg ram_wr;
    reg ram_rd;
    reg is_bit_addr;

    wire [7:0] ram_data_out;
    wire out_bit_data;

    v8051_RAM_module dut (
        .clk(clk),
        .rst(rst),
        .ram_addr(ram_addr),
        .ram_data_in(ram_data_in),
        .in_bit_data(in_bit_data),
        .ram_wr(ram_wr),
        .ram_rd(ram_rd),
        .is_bit_addr(is_bit_addr),
        .ram_data_out(ram_data_out),
        .out_bit_data(out_bit_data)
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        $display("--- Inicio do Teste da RAM 8051 ---");
        $display("Tempo | Tipo  | Endereço | Dado Wr | Dado Rd | Bit Rd");

        rst = 1;
        ram_wr = 0; ram_rd = 0;
        ram_addr = 0; ram_data_in = 0;
        in_bit_data = 0; is_bit_addr = 0;

        @(posedge clk); @(posedge clk);
        rst = 0;
        
        // TESTE 1: VERIFICAR VALORES DE RESET (SFRs)
        @(posedge clk);
        ram_addr = 8'h81; ram_rd = 1;
        @(posedge clk); #1; 
        if(ram_data_out === 8'h07) $display("%t | RESET | SP(81h)  | --      | %h      | - (OK)", $time, ram_data_out);
        else                       $display("%t | RESET | SP(81h)  | --      | %h      | - (ERRO: Esperado 07)", $time, ram_data_out);
        
        ram_rd = 0; // Desabilita leitura

        // ============================================================
        // TESTE 2: ESCRITA E LEITURA DE BYTE (RAM GERAL)
        // ============================================================
        // Escrever AAh no endereço 30h
        @(posedge clk);
        ram_addr = 8'h30; ram_data_in = 8'hAA; ram_wr = 1;
        @(posedge clk); 
        ram_wr = 0; // Termina escrita

        // Ler endereço 30h
        ram_rd = 1;
        @(posedge clk); #1;
        if(ram_data_out === 8'hAA) $display("%t | BYTE  | RAM(30h) | AA      | %h      | - (OK)", $time, ram_data_out);
        else                       $display("%t | BYTE  | RAM(30h) | AA      | %h      | - (ERRO)", $time, ram_data_out);
        ram_rd = 0;

        // ============================================================
        // TESTE 3: ESCRITA E LEITURA EM NOVO SFR (DPL - 82h)
        // ============================================================
        @(posedge clk);
        ram_addr = 8'h82; ram_data_in = 8'h55; ram_wr = 1;
        @(posedge clk);
        ram_wr = 0;

        ram_rd = 1;
        @(posedge clk); #1;
        if(ram_data_out === 8'h55) $display("%t | SFR   | DPL(82h) | 55      | %h      | - (OK)", $time, ram_data_out);
        else                       $display("%t | SFR   | DPL(82h) | 55      | %h      | - (ERRO)", $time, ram_data_out);
        ram_rd = 0;

        // ============================================================
        // TESTE 4: MANIPULAÇÃO DE BIT (Bit Addressing)
        // ============================================================
        // Endereço de BIT 00h corresponde ao Bit 0 do Byte 20h na RAM.
        // Vamos escrever '1' no Bit 00h e depois ler o Byte 20h inteiro.
        
        // Passo A: Limpar byte 20h (Escrever 00)
        @(posedge clk);
        is_bit_addr = 0; ram_addr = 8'h20; ram_data_in = 8'h00; ram_wr = 1;
        @(posedge clk); ram_wr = 0;

        // Passo B: Setar Bit 0 (Endereço de bit 00h)
        @(posedge clk);
        is_bit_addr = 1; // MODO BIT
        ram_addr = 8'h00; // Endereço do bit
        in_bit_data = 1;  // Valor do bit
        ram_wr = 1;
        @(posedge clk); ram_wr = 0;

        // Passo C: Ler o Byte 20h para verificar se virou 01h
        @(posedge clk);
        is_bit_addr = 0; // MODO BYTE
        ram_addr = 8'h20;
        ram_rd = 1;
        @(posedge clk); #1;
        
        if(ram_data_out === 8'h01) $display("%t | BIT->B| Bit 00h  | 1       | %h      | - (OK: Byte 20h virou 01)", $time, ram_data_out);
        else                       $display("%t | BIT->B| Bit 00h  | 1       | %h      | - (ERRO)", $time, ram_data_out);

        // ============================================================
        // TESTE 5: LEITURA DE BIT DIRETA
        // ============================================================
        // Vamos ler o Bit 00h (que acabamos de setar para 1)
        ram_rd = 0;
        @(posedge clk);
        is_bit_addr = 1; // MODO BIT
        ram_addr = 8'h00;
        ram_rd = 1;
        @(posedge clk); #1;
        
        if(out_bit_data === 1'b1) $display("%t | BIT RD| Bit 00h  | -       | -       | 1 (OK)", $time);
        else                      $display("%t | BIT RD| Bit 00h  | -       | -       | %b (ERRO)", $time, out_bit_data);

        $display("--- Fim do Teste ---");
        $stop;
    end

endmodule