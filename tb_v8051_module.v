`timescale 1ns / 1ps

module tb_v8051_module;

    // 1. Sinais de Controle Gerais
    reg clk;
    reg rst;

    // 2. Instanciação do Processador (DUT)
    v8051_module DUT (
        .clk(clk),
        .rst(rst)
    );

    // 3. Geração de Clock (50 MHz -> Período 20ns)
    initial begin
        clk = 0;
        forever #41.66 clk = ~clk;
    end

    // 4. Procedimento de Teste
    initial begin
        $display("--- INICIO DA SIMULACAO DO PROCESSADOR 8051 ---");
        
        // Passo 1: Reset do Sistema
        rst = 1;
        $display("[%0t] Reset Ativado.", $time);
        
        // Mantém reset por 100ns (5 ciclos de clock) para garantir limpeza
        #100; 
        
        rst = 0;
        $display("[%0t] Reset Liberado. CPU deve iniciar Fetch.", $time);

        // Passo 2: Execução Livre
        // O processador vai ler o 'program.hex' da ROM e executar.
        // Vamos deixar rodar por um tempo suficiente para ver várias instruções.
        
        // Dica: Se você usou o exemplo da tese no program.hex, ele tem um loop.
        // 10.000ns deve ser suficiente para ver o inicio.
        #10000; 
        
        $display("--- FIM DA SIMULACAO ---");
        $stop;
    end

    // 5. Monitoramento (Opcional mas Recomendado)
    // Como seu módulo Top Level não tem saídas de portas (p0, p1...),
    // vamos monitorar sinais internos importantes para saber se ele está vivo.
    
    // Nota: Para acessar sinais internos no testbench, usamos o caminho hierárquico:
    // DUT.nome_da_instancia.nome_do_sinal
    
    always @(posedge clk) begin
        // Monitora quando o PC muda (Sinal de que instruções estão sendo buscadas)
        // DUT.U_CTR.pc acessa o Program Counter dentro do Controlador
        if (DUT.U_CTR.pc !== 16'hxxxx) begin
             // $display("[%0t] PC = %h | State = %b", $time, DUT.U_CTR.pc, DUT.U_CTR.cpu_state);
        end
    end

endmodule