module v8051_CTR_module (
    input clk,
    input rst,

    // Entradas de Memória e Dados
    input [7:0] rom_data,       
    input [7:0] ram_data_out,   
    input ram_bit_data_out,     
    input [8:0] dec_op_in,      
    
    // Entradas da ALU
    input [7:0] alu_des_1, input [7:0] alu_des_2,
    input alu_des_cy, input alu_des_ac, input alu_des_ov,

    // Controle ROM
    output reg [11:0] rom_addr,
    output reg rom_rd,

    // Controle RAM
    output reg [7:0] ram_addr,
    output reg [7:0] ram_data_in, 
    output reg ram_bit_data_in,   
    output reg ram_wr,
    output reg ram_rd,
    output reg is_bit_addr,

    // Controle ALU
    output reg [3:0] alu_op_code,
    output reg [7:0] alu_src_1, output reg [7:0] alu_src_2, output reg [7:0] alu_src_3,
    output reg alu_src_cy, output reg alu_src_ac,

    // Controle Decoder
    output [7:0] dec_op_out 
);

    // --- MÁQUINA DE ESTADOS (CS) ---
    localparam CS_0 = 4'b0001, CS_1 = 4'b0010, CS_2 = 4'b0100, CS_3 = 4'b1000;

    // --- PARÂMETROS ALU ---
    localparam ALU_NOP=0, ALU_ADD=1, ALU_SUB=2, ALU_RLC=11, ALU_RRC=13, ALU_PCSADD=14, ALU_PCUADD=15;

    // --- IDs DE INSTRUÇÃO (Devem bater com v8051_DEC_module) ---
    localparam ID_NOP         = 7'b0000000; 
    localparam ID_RLC         = 7'b0011011;
    localparam ID_RRC         = 7'b0010011;
    localparam ID_SJMP        = 7'b1000000;
    localparam ID_MOV_A_IMM   = 7'b1000001;
    localparam ID_MOV_DIR_IMM = 7'b1000010;
    localparam ID_MOV_Rn_IMM  = 7'b1000011;
    localparam ID_MOV_DIR_A   = 7'b1000100;
    localparam ID_XCH_A_DIR   = 7'b1000101;
    localparam ID_DJNZ_Rn     = 7'b1000110;

    // --- Registradores Internos ---
    reg [3:0] cpu_state;
    reg [7:0] exe_state;
    reg [15:0] pc;       
    reg [7:0] op_reg1, op_reg2, op_reg3;
    
    assign dec_op_out = op_reg1;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cpu_state <= CS_0;
            exe_state <= 0;
            pc <= 16'h0000;
            rom_rd <= 0; ram_wr <= 0; ram_rd <= 0;
            alu_op_code <= ALU_NOP;
            is_bit_addr <= 0;
        end else begin
            // Default: Desabilita pulsos para evitar glitches
            rom_rd <= 0; ram_wr <= 0; ram_rd <= 0; alu_op_code <= ALU_NOP;
            
            case (cpu_state)
                // ============================================================
                // CS_0: RESET CYCLE (Init P0..P3, SP)
                // ============================================================
                CS_0: begin
                    case (exe_state)
                        0: begin ram_addr <= 8'h80; ram_data_in <= 8'hFF; ram_wr <= 1; exe_state <= 1; end // P0
                        1: begin ram_addr <= 8'h90; ram_data_in <= 8'hFF; ram_wr <= 1; exe_state <= 2; end // P1
                        2: begin ram_addr <= 8'hA0; ram_data_in <= 8'hFF; ram_wr <= 1; exe_state <= 3; end // P2
                        3: begin ram_addr <= 8'hB0; ram_data_in <= 8'hFF; ram_wr <= 1; exe_state <= 4; end // P3
                        4: begin ram_addr <= 8'h81; ram_data_in <= 8'h07; ram_wr <= 1; exe_state <= 5; end // SP
                        5: begin cpu_state <= CS_2; exe_state <= 0; end
                        default: exe_state <= exe_state + 1;
                    endcase
                end

                // ============================================================
                // CS_2: FETCH & DECODE 
                // ============================================================
                CS_2: begin
                    case (exe_state)
                        0: begin 
                            rom_addr <= pc[11:0]; rom_rd <= 1; 
                            exe_state <= 1; 
                        end
                        1: begin // Inc PC
                            alu_src_1 <= pc[7:0]; alu_src_2 <= pc[15:8]; alu_src_3 <= 8'h01;
                            alu_op_code <= ALU_PCUADD;
                            exe_state <= 2;
                        end
                        2: begin // Latch Opcode, Update PC
                            op_reg1 <= rom_data; 
                            pc <= {alu_des_2, alu_des_1}; 
                            exe_state <= 3;
                        end
                        3: begin // Check Byte 2
                            if (dec_op_in[7]) begin 
                                rom_addr <= pc[11:0]; rom_rd <= 1; 
                                alu_src_1 <= pc[7:0]; alu_src_2 <= pc[15:8]; alu_src_3 <= 8'h01;
                                alu_op_code <= ALU_PCUADD;
                                exe_state <= 4;
                            end else begin
                                exe_state <= 7; 
                            end
                        end
                        // --- CORREÇÃO DE TIMING NO FETCH ---
                        4: begin // ES_4: Verificar 3º Byte e Salvar o 2º
                            // 1. Manda atualizar o registrador PC para o valor que a ALU calculou (Ex: 002)
                            // Nota: O 'pc' só vai mudar de verdade no FINAL deste ciclo de clock.
                            pc <= {alu_des_2, alu_des_1}; 
                            
                            // 2. Salva o 2º Byte (Endereço F0) que está no barramento AGORA
                            if (dec_op_in[7]) op_reg2 <= rom_data; 

                            // 3. Se a instrução tiver 3 Bytes (dec_op_in[8] == 1), precisamos buscar o próximo dado (12)
                            if (dec_op_in[8]) begin
                                
                                // --- A CORREÇÃO ESTÁ AQUI ---
                                // Antes estava: rom_addr <= pc[11:0]; (Isso pegava o PC velho, 001)
                                // Agora usamos o resultado da ALU direto (o PC novo, 002)
                                rom_addr <= {alu_des_2[3:0], alu_des_1}; 
                                rom_rd <= 1; 
                                
                                // --- CORREÇÃO EXTRA PARA A ALU ---
                                // Preparamos a ALU para calcular o PRÓXIMO endereço (003) para a próxima instrução.
                                // Usamos o resultado atual (alu_des = 002) + 1
                                alu_src_1 <= alu_des_1; 
                                alu_src_2 <= alu_des_2; 
                                alu_src_3 <= 8'h01;
                                alu_op_code <= ALU_PCUADD;
                            end
                            
                            exe_state <= 5;
                        end
                        
                        5: begin // ES_5:
                            // Se pediu 3º byte no passo anterior, atualiza PC agora
                            if (dec_op_in[8]) pc <= {alu_des_2, alu_des_1};
                            
                            // (Removemos a captura tardia de op_reg2 daqui)
                            
                            exe_state <= 6;
                        end
                        6: begin // Store Op3
                            op_reg3 <= rom_data; 
                            exe_state <= 7;
                        end
                        7: begin // Go Execute
                            cpu_state <= CS_3; exe_state <= 0;
                        end
                    endcase
                end

                // ============================================================
                // CS_3: EXECUTE
                // ============================================================
                CS_3: begin
                    case (dec_op_in[6:0])
                        
                        // --- NOP ---
                        ID_NOP: begin cpu_state <= CS_2; exe_state <= 0; end

                        // MOV direct, #data (3 Bytes)
                        // Lembrete: op_reg2 tem o Endereço (F0), op_reg3 tem o Dado (12)
                        ID_MOV_DIR_IMM: begin
                            case(exe_state)
                                0: begin 
                                    ram_addr <= op_reg2;     // Coloca F0 no barramento
                                    ram_data_in <= op_reg3;  // Coloca 12 no barramento
                                    ram_wr <= 1;             // Pulso de escrita
                                    exe_state <= 1; 
                                end
                                1: begin 
                                    ram_wr <= 0;             // Desliga escrita
                                    cpu_state <= CS_2;       // Volta para Fetch
                                    exe_state <= 0; 
                                end
                            endcase
                        end

                        // --- MOV A, #data (2 Bytes) ---
                        ID_MOV_A_IMM: begin
                            case(exe_state)
                                0: begin ram_addr <= 8'hE0; ram_data_in <= op_reg2; ram_wr <= 1; exe_state <= 1; end
                                1: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- MOV Rn, #data (2 Bytes) ---
                        // Para simplificar, assumimos Banco 0 (R0..R7 = 00h..07h)
                        // Opcode 78..7F -> ID_MOV_Rn_IMM. O registrador é (Opcode & 0x07)
                        ID_MOV_Rn_IMM: begin
                            case(exe_state)
                                0: begin 
                                    ram_addr <= (op_reg1 & 8'h07); // Endereço R0-R7
                                    ram_data_in <= op_reg2; 
                                    ram_wr <= 1; 
                                    exe_state <= 1; 
                                end
                                1: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- MOV direct, A (2 Bytes) ---
                        ID_MOV_DIR_A: begin
                            case(exe_state)
                                0: begin ram_addr <= 8'hE0; ram_rd <= 1; exe_state <= 1; end // Ler ACC
                                1: begin ram_addr <= op_reg2; ram_data_in <= ram_data_out; ram_wr <= 1; exe_state <= 2; end
                                2: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- XCH A, direct (2 Bytes) ---
                        ID_XCH_A_DIR: begin
                            case(exe_state)
                                0: begin ram_addr <= 8'hE0; ram_rd <= 1; exe_state <= 1; end // Ler ACC
                                1: begin 
                                    alu_src_1 <= ram_data_out; // Salva ACC
                                    ram_addr <= op_reg2; ram_rd <= 1; // Ler Direct
                                    exe_state <= 2; 
                                end
                                2: begin 
                                    // Escreve ACC velho no Direct
                                    ram_addr <= op_reg2; ram_data_in <= alu_src_1; ram_wr <= 1;
                                    alu_src_2 <= ram_data_out; // Salva Direct velho
                                    exe_state <= 3; 
                                end
                                3: begin 
                                    // Escreve Direct velho no ACC
                                    ram_addr <= 8'hE0; ram_data_in <= alu_src_2; ram_wr <= 1;
                                    exe_state <= 4; 
                                end
                                4: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- RLC A (1 Byte) ---
                        ID_RLC: begin
                            case(exe_state)
                                0: begin ram_addr <= 8'hE0; ram_rd <= 1; exe_state <= 1; end
                                1: begin 
                                    alu_src_1 <= ram_data_out; alu_src_cy <= 0; // (Simplificado)
                                    alu_op_code <= ALU_RLC; exe_state <= 2; 
                                end
                                2: begin ram_addr <= 8'hE0; ram_data_in <= alu_des_1; ram_wr <= 1; exe_state <= 3; end
                                3: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- RRC A (1 Byte) ---
                        ID_RRC: begin
                            case(exe_state)
                                0: begin ram_addr <= 8'hE0; ram_rd <= 1; exe_state <= 1; end
                                1: begin alu_src_1 <= ram_data_out; alu_op_code <= ALU_RRC; exe_state <= 2; end
                                2: begin ram_addr <= 8'hE0; ram_data_in <= alu_des_1; ram_wr <= 1; exe_state <= 3; end
                                3: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- SJMP rel (2 Bytes) ---
                        ID_SJMP: begin
                            case(exe_state)
                                0: begin 
                                    alu_src_1 <= pc[7:0]; alu_src_2 <= pc[15:8]; alu_src_3 <= op_reg2;
                                    alu_op_code <= ALU_PCSADD; exe_state <= 1; 
                                end
                                1: begin pc <= {alu_des_2, alu_des_1}; cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        // --- DJNZ Rn, rel (2 Bytes) ---
                        ID_DJNZ_Rn: begin
                            case(exe_state)
                                0: begin // Ler Rn
                                    ram_addr <= (op_reg1 & 8'h07); ram_rd <= 1; exe_state <= 1; 
                                end
                                1: begin // Dec
                                    alu_src_1 <= ram_data_out; alu_src_2 <= 8'h01; alu_op_code <= ALU_SUB;
                                    exe_state <= 2; 
                                end
                                2: begin // Write Back e Check Zero
                                    ram_addr <= (op_reg1 & 8'h07); ram_data_in <= alu_des_1; ram_wr <= 1;
                                    if (alu_des_1 != 0) begin // Jump
                                        alu_src_1 <= pc[7:0]; alu_src_2 <= pc[15:8]; alu_src_3 <= op_reg2;
                                        alu_op_code <= ALU_PCSADD; exe_state <= 3;
                                    end else begin // No Jump
                                        exe_state <= 4; 
                                    end
                                end
                                3: begin pc <= {alu_des_2, alu_des_1}; cpu_state <= CS_2; exe_state <= 0; end
                                4: begin cpu_state <= CS_2; exe_state <= 0; end
                            endcase
                        end

                        default: begin cpu_state <= CS_2; exe_state <= 0; end
                    endcase
                end
            endcase
        end
    end
endmodule