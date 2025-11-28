module v8051_RAM_module (
    input clk,
    input rst,
    
    input [7:0] ram_addr,      
    input [7:0] ram_data_in,    
    input in_bit_data,         
    input ram_wr,            
    input ram_rd,               
    input is_bit_addr,        
    
    output reg [7:0] ram_data_out, 
    output reg out_bit_data,

    // Saídas para observação externa (Testbench)
    output [7:0] p0,
    output [7:0] p1,
    output [7:0] p2,
    output [7:0] p3
);

    // 1. Memória Interna (Lower 128 Bytes: 00h - 7Fh)
    reg [7:0] iram [0:127];
    
    // 2. SFRs - Special Function Registers (Mapped 80h - FFh)
    
    // Portas
    reg [7:0] sfr_P0, sfr_P1, sfr_P2, sfr_P3; // 80h, 90h, A0h, B0h
    
    // CPU Control
    reg [7:0] sfr_SP;   // 81h Stack Pointer
    reg [7:0] sfr_DPL;  // 82h Data Pointer Low
    reg [7:0] sfr_DPH;  // 83h Data Pointer High
    reg [7:0] sfr_PCON; // 87h Power Control
    reg [7:0] sfr_PSW;  // D0h Program Status Word
    reg [7:0] sfr_ACC;  // E0h Accumulator
    reg [7:0] sfr_B;    // F0h B Register

    // Timers & Serial
    reg [7:0] sfr_TCON, sfr_TMOD; // 88h, 89h
    reg [7:0] sfr_TL0, sfr_TL1;   // 8Ah, 8Bh
    reg [7:0] sfr_TH0, sfr_TH1;   // 8Ch, 8Dh
    reg [7:0] sfr_SCON, sfr_SBUF; // 98h, 99h
    
    // Interrupts
    reg [7:0] sfr_IE, sfr_IP;     // A8h, B8h

    // --- Assigns para Saídas Externas ---
    assign p0 = sfr_P0;
    assign p1 = sfr_P1;
    assign p2 = sfr_P2;
    assign p3 = sfr_P3;

    // Variáveis auxiliares para lógica de bit
    integer bit_index;
    reg [7:0] byte_addr_from_bit;

    // Inicialização e Reset
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Limpa RAM Geral
            for (i=0; i<128; i=i+1) iram[i] <= 8'h00;
            
            // Valores de Reset dos SFRs (Conforme Datasheet 8051)
            sfr_P0 <= 8'hFF; sfr_P1 <= 8'hFF; sfr_P2 <= 8'hFF; sfr_P3 <= 8'hFF;
            sfr_SP <= 8'h07; 
            sfr_ACC <= 8'h00; sfr_B <= 8'h00; sfr_PSW <= 8'h00; //////
            sfr_DPL <= 8'h00; sfr_DPH <= 8'h00;
            sfr_PCON <= 8'h00;
            sfr_TCON <= 8'h00; sfr_TMOD <= 8'h00;
            sfr_TL0 <= 8'h00; sfr_TL1 <= 8'h00;
            sfr_TH0 <= 8'h00; sfr_TH1 <= 8'h00;
            sfr_IE <= 8'h00;  sfr_IP <= 8'h00;
            sfr_SCON <= 8'h00; sfr_SBUF <= 8'h00;

            ram_data_out <= 8'h00;
            out_bit_data <= 1'b0;
        end 
        else begin
            
            // ============================================================
            // MODO DE BIT
            // ============================================================
            if (is_bit_addr) begin
                
                bit_index = ram_addr[2:0]; // Seleciona qual bit (0-7)
                
                if (ram_addr < 8'h80) begin
                    // Endereçamento de Bit na RAM (00h-7Fh mapeado em 20h-2Fh)
                    byte_addr_from_bit = 8'h20 + ram_addr[7:3];
                    
                    if (ram_wr) begin
                        iram[byte_addr_from_bit][bit_index] <= in_bit_data;
                    end
                    if (ram_rd) begin
                        out_bit_data <= iram[byte_addr_from_bit][bit_index];
                    end
                end 
                else begin                     
                    // Acesso a Bits de SFRs (Apenas os divisíveis por 8 são bit-addressable)
                    // Exemplo: PSW (D0h)
                    if (ram_addr >= 8'hD0 && ram_addr <= 8'hD7) begin
                        if (ram_wr) sfr_PSW[bit_index] <= in_bit_data;
                        if (ram_rd) out_bit_data <= sfr_PSW[bit_index];
                    end
                    // Exemplo: ACC (E0h)
                    else if (ram_addr >= 8'hE0 && ram_addr <= 8'hE7) begin
                        if (ram_wr) sfr_ACC[bit_index] <= in_bit_data;
                        if (ram_rd) out_bit_data <= sfr_ACC[bit_index];
                    end
                    // Exemplo: B (F0h)
                    else if (ram_addr >= 8'hF0 && ram_addr <= 8'hF7) begin
                        if (ram_wr) sfr_B[bit_index] <= in_bit_data;
                        if (ram_rd) out_bit_data <= sfr_B[bit_index];
                    end
                    // (P0, P1, P2, P3, IE, IP, TCON, SCON também seriam acessíveis aqui)
                end
            end 
            
            // ============================================================
            // MODO DE BYTE
            // ============================================================
            else begin
                // Acesso à RAM Inferior (00h - 7Fh)
                if (ram_addr < 8'h80) begin
                    if (ram_wr) iram[ram_addr] <= ram_data_in;
                    if (ram_rd) ram_data_out <= iram[ram_addr];
                end
                
                // Acesso aos SFRs (80h - FFh)
                else begin
                    // --- ESCRITA NOS SFRs ---
                    if (ram_wr) begin
                        case (ram_addr)
                            8'h80: sfr_P0 <= ram_data_in;
                            8'h81: sfr_SP <= ram_data_in;
                            8'h82: sfr_DPL <= ram_data_in;
                            8'h83: sfr_DPH <= ram_data_in;
                            8'h87: sfr_PCON <= ram_data_in;
                            8'h88: sfr_TCON <= ram_data_in;
                            8'h89: sfr_TMOD <= ram_data_in;
                            8'h8A: sfr_TL0 <= ram_data_in;
                            8'h8B: sfr_TL1 <= ram_data_in;
                            8'h8C: sfr_TH0 <= ram_data_in;
                            8'h8D: sfr_TH1 <= ram_data_in;
                            
                            8'h90: sfr_P1 <= ram_data_in;
                            8'h98: sfr_SCON <= ram_data_in;
                            8'h99: sfr_SBUF <= ram_data_in;
                            
                            8'hA0: sfr_P2 <= ram_data_in;
                            8'hA8: sfr_IE <= ram_data_in;
                            
                            8'hB0: sfr_P3 <= ram_data_in;
                            8'hB8: sfr_IP <= ram_data_in;
                            
                            8'hD0: sfr_PSW <= ram_data_in;
                            8'hE0: sfr_ACC <= ram_data_in;
                            8'hF0: sfr_B <= ram_data_in; // Registrador B (F0h)
                        endcase
                    end
                    
                    // --- LEITURA DOS SFRs ---
                    if (ram_rd) begin
                        case (ram_addr)
                            8'h80: ram_data_out <= sfr_P0;
                            8'h81: ram_data_out <= sfr_SP;
                            8'h82: ram_data_out <= sfr_DPL;
                            8'h83: ram_data_out <= sfr_DPH;
                            8'h87: ram_data_out <= sfr_PCON;
                            8'h88: ram_data_out <= sfr_TCON;
                            8'h89: ram_data_out <= sfr_TMOD;
                            8'h8A: ram_data_out <= sfr_TL0;
                            8'h8B: ram_data_out <= sfr_TL1;
                            8'h8C: ram_data_out <= sfr_TH0;
                            8'h8D: ram_data_out <= sfr_TH1;
                            
                            8'h90: ram_data_out <= sfr_P1;
                            8'h98: ram_data_out <= sfr_SCON;
                            8'h99: ram_data_out <= sfr_SBUF;
                            
                            8'hA0: ram_data_out <= sfr_P2;
                            8'hA8: ram_data_out <= sfr_IE;
                            
                            8'hB0: ram_data_out <= sfr_P3;
                            8'hB8: ram_data_out <= sfr_IP;
                            
                            8'hD0: ram_data_out <= sfr_PSW;
                            8'hE0: ram_data_out <= sfr_ACC;
                            8'hF0: ram_data_out <= sfr_B; // Registrador B (F0h)
                            
                            default: ram_data_out <= 8'h00;
                        endcase
                    end
                end
            end
        end
    end
endmodule