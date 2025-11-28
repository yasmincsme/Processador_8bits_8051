module v8051_module (
    input clk,
    input rst
);

    // ============================================================
    // 1. DECLARAÇÃO DOS FIOS (WIRES) - O BARRAMENTO DO SISTEMA
    // ============================================================

    // --- Interface ROM <-> Controller ---
    wire [11:0] w_rom_addr;
    wire [7:0]  w_rom_data;
    wire        w_rom_rd;

    // --- Interface RAM <-> Controller ---
    wire [7:0]  w_ram_addr;
    wire [7:0]  w_ram_data_in;  // Do Controller para a RAM
    wire [7:0]  w_ram_data_out; // Da RAM para o Controller
    wire        w_ram_wr;
    wire        w_ram_rd;
    
    // Sinais de Bit da RAM
    wire        w_is_bit_addr;
    wire        w_ram_bit_data_in;  
    wire        w_ram_bit_data_out;

    // --- Interface ALU <-> Controller ---
    wire [3:0]  w_alu_op_code;
    wire [7:0]  w_alu_src_1;
    wire [7:0]  w_alu_src_2;
    wire [7:0]  w_alu_src_3;
    wire        w_alu_src_cy;
    wire        w_alu_src_ac;
    
    wire [7:0]  w_alu_des_1;
    wire [7:0]  w_alu_des_2;
    wire        w_alu_des_cy;
    wire        w_alu_des_ac;
    wire        w_alu_des_ov;

    // --- Interface Decoder <-> Controller ---
    wire [7:0]  w_dec_op_from_ctr; // Opcode cru saindo do Controller (Entra no DEC)
    wire [8:0]  w_dec_op_to_ctr;   // Flags decodificadas saindo do Decoder (Volta pro CTR)

    // ============================================================
    // 2. INSTANCIAÇÃO DOS MÓDULOS (Nomes conforme Screenshot)
    // ============================================================

    // --- CONTROLADOR ---
    v8051_CTR_module U_CTR (
        .clk(clk), 
        .rst(rst),
        
        // Interface com ROM
        .rom_addr(w_rom_addr), 
        .rom_data(w_rom_data), 
        .rom_rd(w_rom_rd),
        
        // Interface com RAM
        .ram_addr(w_ram_addr), 
        .ram_data_in(w_ram_data_in), 
        .ram_data_out(w_ram_data_out),
        .ram_bit_data_in(w_ram_bit_data_in), 
        .ram_bit_data_out(w_ram_bit_data_out),
        .ram_wr(w_ram_wr), 
        .ram_rd(w_ram_rd), 
        .is_bit_addr(w_is_bit_addr),

        // Interface com ALU
        .alu_op_code(w_alu_op_code),
        .alu_src_1(w_alu_src_1), 
        .alu_src_2(w_alu_src_2), 
        .alu_src_3(w_alu_src_3),
        .alu_src_cy(w_alu_src_cy), 
        .alu_src_ac(w_alu_src_ac),
        
        .alu_des_1(w_alu_des_1), 
        .alu_des_2(w_alu_des_2),
        .alu_des_cy(w_alu_des_cy), 
        .alu_des_ac(w_alu_des_ac), 
        .alu_des_ov(w_alu_des_ov),

        // Interface com Decoder
        .dec_op_out(w_dec_op_from_ctr), 
        .dec_op_in(w_dec_op_to_ctr)     
    );

    // --- MEMÓRIA DE PROGRAMA (ROM) ---
    v8051_ROM_module U_ROM (
        .clk(clk),
        .rom_rd(w_rom_rd),
        .rom_addr(w_rom_addr),
        .rom_data(w_rom_data)
    );

    // --- MEMÓRIA DE DADOS (RAM) ---
    v8051_RAM_module U_RAM (
        .clk(clk),
        .rst(rst),
        .ram_addr(w_ram_addr),
        .ram_data_in(w_ram_data_in),
        .in_bit_data(w_ram_bit_data_in), // Conectado ao fio de bit in
        .ram_wr(w_ram_wr),
        .ram_rd(w_ram_rd),
        .is_bit_addr(w_is_bit_addr),
        .ram_data_out(w_ram_data_out),
        .out_bit_data(w_ram_bit_data_out) // Conectado ao fio de bit out
    );

    // --- DECODIFICADOR ---
    v8051_DEC_module U_DEC (
        .op_code_in(w_dec_op_from_ctr), 
        .op_code_out(w_dec_op_to_ctr)   
    );

    // --- ALU (Arithmetic Logic Unit) ---
    v8051_ALU_module U_ALU (
        .alu_op_code(w_alu_op_code),
        .src_1(w_alu_src_1),
        .src_2(w_alu_src_2),
        .src_3(w_alu_src_3),
        .src_cy(w_alu_src_cy),
        .src_ac(w_alu_src_ac),
        
        .des_1(w_alu_des_1),
        .des_2(w_alu_des_2),
        .des_cy(w_alu_des_cy),
        .des_ac(w_alu_des_ac),
        .des_ov(w_alu_des_ov)
    );

endmodule