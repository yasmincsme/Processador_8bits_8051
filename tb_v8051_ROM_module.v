`timescale 1ns / 1ps

module tb_v8051_ROM_module;

    reg clk;
    reg rom_rd;
    reg [11:0] rom_addr;
    wire [7:0] rom_data;

    v8051_ROM_module dut (
        .clk(clk),
        .rom_rd(rom_rd),
        .rom_addr(rom_addr),
        .rom_data(rom_data)
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        $dumpvars(0, tb_v8051_ROM_module);

        rom_rd = 0;
        rom_addr = 0;
        
        $display("Iniciando Teste da ROM...");
        $display("Tempo\tAddr\tDado (Hex)");
        $display("-------------------------");

        repeat(2) @(posedge clk);

        rom_rd = 1; 

        rom_addr = 12'h000;
        @(posedge clk); 
        #1;
        
        rom_addr = 12'h001;
        @(posedge clk); 
        #1; 
        
        rom_addr = 12'h002;
        @(posedge clk); 
        #1;

        rom_addr = 12'h003;
        @(posedge clk); 
        #1;

        rom_addr = 12'h004;
        @(posedge clk); 
        #1;

        rom_rd = 0;
        rom_addr = 12'h005; 
        @(posedge clk);
        #1;

        //Finaliza
        repeat(2) @(posedge clk);
        $display("-------------------------");
        $display("Teste Finalizado.");
        $stop;
    end

endmodule