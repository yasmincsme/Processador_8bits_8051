module v8051_DEC_module (
    input [7:0] op_code_in,  
    output reg [8:0] op_code_out 
    // [8]: 3º Byte? | [7]: 2º Byte? | [6:0]: ID
);

    // --- IDs das Instruções (Adicionei todas as necessárias para o teste) ---
    localparam ID_NOP         = 7'b0000000; // 00
    localparam ID_AJMP        = 7'b0000001; 
    localparam ID_LJMP        = 7'b0000010; 
    localparam ID_RR          = 7'b0000011; // 03 (RR A) - Não usado no teste, mas padrão
    localparam ID_INC         = 7'b0000100; 
    localparam ID_JBC         = 7'b0010000; 
    localparam ID_ACALL       = 7'b0010001; 
    localparam ID_LCALL       = 7'b0010010; 
    localparam ID_RRC         = 7'b0010011; // 13 (RRC A)
    localparam ID_DEC         = 7'b0010100; 
    localparam ID_JB          = 7'b0010000; 
    localparam ID_RET         = 7'b0010000; 
    localparam ID_RL          = 7'b0010000; 
    localparam ID_ADD_IMM     = 7'b0011000; 
    localparam ID_JNB         = 7'b0011000; 
    localparam ID_RETI        = 7'b0011000; 
    localparam ID_RLC         = 7'b0011011; // 33 (RLC A)
    localparam ID_ADD_DIR     = 7'b0011100; 
    localparam ID_JC          = 7'b0100000; 
    localparam ID_ORL_DIR_A   = 7'b0100000; 
    localparam ID_ORL_DIR_IMM = 7'b0100000; 
    localparam ID_JNC         = 7'b0101000; 
    localparam ID_ANL_DIR_A   = 7'b0101000; 
    localparam ID_ANL_DIR_IMM = 7'b0101000; 
    localparam ID_JZ          = 7'b0110000; 
    localparam ID_XRL_DIR_A   = 7'b0110000; 
    localparam ID_XRL_DIR_IMM = 7'b0110000; 
    localparam ID_JNZ         = 7'b0111000; 
    
    // --- IDs ESPECÍFICOS PARA O SEU TESTE ---
    localparam ID_SJMP        = 7'b1000000; // 80 (SJMP rel)
    localparam ID_MOV_A_IMM   = 7'b1000001; // 74 (MOV A, #data)
    localparam ID_MOV_DIR_IMM = 7'b1000010; // 75 (MOV direct, #data)
    localparam ID_MOV_Rn_IMM  = 7'b1000011; // 78-7F (MOV Rn, #data) -> 7D é R5
    localparam ID_MOV_DIR_A   = 7'b1000100; // F5 (MOV direct, A)
    localparam ID_XCH_A_DIR   = 7'b1000101; // C5 (XCH A, direct)
    localparam ID_DJNZ_Rn     = 7'b1000110; // D8-DF (DJNZ Rn, rel) -> DD é R5

    always @(*) begin
        case (op_code_in)
            // --- 1 BYTE ---
            8'h00: op_code_out = {2'b00, ID_NOP}; // NOP
            8'h33: op_code_out = {2'b00, ID_RLC}; // RLC A
            8'h13: op_code_out = {2'b00, ID_RRC}; // RRC A

            // --- 2 BYTES ([7]=1) ---
            8'h74: op_code_out = {1'b0, 1'b1, ID_MOV_A_IMM};  // MOV A, #data
            8'h7D: op_code_out = {1'b0, 1'b1, ID_MOV_Rn_IMM}; // MOV R5, #data
            8'hF5: op_code_out = {1'b0, 1'b1, ID_MOV_DIR_A};  // MOV direct, A
            8'hC5: op_code_out = {1'b0, 1'b1, ID_XCH_A_DIR};  // XCH A, direct
            8'hDD: op_code_out = {1'b0, 1'b1, ID_DJNZ_Rn};    // DJNZ R5, rel
            8'h80: op_code_out = {1'b0, 1'b1, ID_SJMP};       // SJMP rel

            // --- 3 BYTES ([8]=1, [7]=1) ---
            8'h75: op_code_out = {1'b1, 1'b1, ID_MOV_DIR_IMM}; // MOV direct, #data

            // Default NOP
            default: op_code_out = {2'b00, ID_NOP};
        endcase
    end
endmodule