module v8051_ROM_module (
    input wire clk,           
    input wire rom_rd,        
    input wire [11:0] rom_addr,
    output reg [7:0] rom_data  
);

    // Definição da Matriz de Memória (4096 x 8 bits)
    (* rom_style = "block" *)
    reg [7:0] mem [0:4095];

    // Carregamento do Firmware (Arquivo Hexadecimal)
    initial begin
        $readmemh("program.hex", mem);
    end

    // Lógica de Leitura Síncrona
    always @(posedge clk) begin
        if (rom_rd) begin
            rom_data <= mem[rom_addr];
        end
    end

endmodule