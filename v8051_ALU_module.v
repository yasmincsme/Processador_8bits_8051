module v8051_ALU_module (
    input [3:0] alu_op_code, 
    input [7:0] src_1,        
    input [7:0] src_2,       
    input [7:0] src_3,        
    input src_cy,            
    input src_ac,           

    output reg [7:0] des_1, 
    output reg [7:0] des_2,
    output reg des_cy, 
    output reg des_ac, 
    output reg des_ov
);

    // --- Wires para Módulos Complexos (Aritmética e Shifts) ---
    // Nota: Removi os wires das lógicas simples (AND, OR, etc) pois faremos direto no case.
    
    wire [7:0] add_des1;
    wire add_des_cy, add_des_ac, add_des_ov;

    wire [7:0] sub_des1;
    wire sub_des_cy, sub_des_ac, sub_des_ov;

    wire [7:0] mul_des1, mul_des2;
    wire mul_des_cy, mul_des_ac, mul_des_ov;

    wire [7:0] div_des1, div_des2;
    wire div_des_cy, div_des_ac, div_des_ov;

    wire [7:0] da_des1;
    wire da_des_cy, da_des_ac, da_des_ov;

    wire [7:0] rl_des1, rl_des2, rlc_des1, rlc_des2, rr_des1, rr_des2, rrc_des1, rrc_des2;
    wire rl_des_cy, rl_des_ac, rl_des_ov;
    wire rlc_des_cy, rlc_des_ac, rlc_des_ov;
    wire rr_des_cy, rr_des_ac, rr_des_ov;
    wire rrc_des_cy, rrc_des_ac, rrc_des_ov;

    wire [7:0] pcuadd_des1, pcuadd_des2, pcsadd_des1, pcsadd_des2;
    wire pcuadd_des_cy, pcuadd_des_ac, pcuadd_des_ov;
    wire pcsadd_des_cy, pcsadd_des_ac, pcsadd_des_ov;

    // --- Instanciação de Operações Complexas ---
    // Mantemos instâncias onde o cálculo de flags (AC, OV) é chato de fazer comportamentalmente.
    
    add U_ADD (.src_1(src_1), .src_2(src_2), .des_1(add_des1), .des_cy(add_des_cy), .des_ac(add_des_ac), .des_ov(add_des_ov));
    sub U_SUB (.src_1(src_1), .src_2(src_2), .src_cy(src_cy), .src_ac(src_ac), .des_1(sub_des1), .des_cy(sub_des_cy), .des_ac(sub_des_ac), .des_ov(sub_des_ov));
    mul U_MUL (.src_1(src_1), .src_2(src_2), .des_1(mul_des1), .des_2(mul_des2), .des_cy(mul_des_cy), .des_ac(mul_des_ac), .des_ov(mul_des_ov));
    div U_DIV (.src_1(src_1), .src_2(src_2), .des_1(div_des1), .des_2(div_des2), .des_cy(div_des_cy), .des_ac(div_des_ac), .des_ov(div_des_ov));
    da  U_DA  (.src_1(src_1), .src_cy(src_cy), .src_ac(src_ac), .des_1(da_des1), .des_cy(da_des_cy), .des_ac(da_des_ac), .des_ov(da_des_ov));
    
    // SHIFT/ROTAÇÃO 
    rl  U_RL  (.src_1(src_1), .src_2(src_2), .des_1(rl_des1), .des_2(rl_des2), .des_cy(rl_des_cy), .des_ac(rl_des_ac), .des_ov(rl_des_ov));
    rlc U_RLC (.src_1(src_1), .src_2(src_2), .src_cy(src_cy), .des_1(rlc_des1), .des_2(rlc_des2), .des_cy(rlc_des_cy), .des_ac(rlc_des_ac), .des_ov(rlc_des_ov));
    rr  U_RR  (.src_1(src_1), .src_2(src_2), .des_1(rr_des1), .des_2(rr_des2), .des_cy(rr_des_cy), .des_ac(rr_des_ac), .des_ov(rr_des_ov));
    rrc U_RRC (.src_1(src_1), .src_2(src_2), .src_cy(src_cy), .des_1(rrc_des1), .des_2(rrc_des2), .des_cy(rrc_des_cy), .des_ac(rrc_des_ac), .des_ov(rrc_des_ov));

    // PC UPDATE
    pcuadd U_PCUADD (.src_1(src_1), .src_2(src_2), .src_3(src_3), .des_1(pcuadd_des1), .des_2(pcuadd_des2), 
                     .des_cy(pcuadd_des_cy), .des_ac(pcuadd_des_ac), .des_ov(pcuadd_des_ov));
    pcsadd U_PCSADD (.src_1(src_1), .src_2(src_2), .src_3(src_3), .des_1(pcsadd_des1), .des_2(pcsadd_des2), 
                     .des_cy(pcsadd_des_cy), .des_ac(pcsadd_des_ac), .des_ov(pcsadd_des_ov));

    // --- Multiplexador de Saída ---
    always @(*) begin
        // 1. DEFAULT VALUES (Segurança contra Latches e Fios Flutuando)
        // Isso resolve o seu problema principal: des_2 sempre começa valendo 0.
        des_1  = 8'h00; 
        des_2  = 8'h00;
        des_cy = 1'b0; 
        des_ac = 1'b0; 
        des_ov = 1'b0; 

        case (alu_op_code)
            // Aritmética Complexa
            4'b0001: begin // ADD
                des_1 = add_des1; 
                // des_2 permanece 0 (Default)
                des_cy = add_des_cy; des_ac = add_des_ac; des_ov = add_des_ov;
            end
            4'b0010: begin // SUB
                des_1 = sub_des1; 
                // des_2 permanece 0 (Default)
                des_cy = sub_des_cy; des_ac = sub_des_ac; des_ov = sub_des_ov;
            end
            4'b0011: begin // MUL
                des_1 = mul_des1; des_2 = mul_des2; // Aqui sobreescrevemos o default de des_2
                des_cy = mul_des_cy; des_ac = mul_des_ac; des_ov = mul_des_ov;
            end
            4'b0100: begin // DIV
                des_1 = div_des1; des_2 = div_des2; 
                des_cy = div_des_cy; des_ac = div_des_ac; des_ov = div_des_ov;
            end
            4'b0101: begin // DA
                des_1 = da_des1; 
                des_cy = da_des_cy; des_ac = da_des_ac; des_ov = da_des_ov;
            end
            
            // Lógica Simples (Behavioral - Sem instanciar módulos)
            4'b0110: begin // NOT
                des_1 = ~src_1;
                // des_2 = 0, Flags = 0 (Defaults)
            end
            4'b0111: begin // AND
                des_1 = src_1 & src_2;
            end
            4'b1000: begin // XOR
                des_1 = src_1 ^ src_2;
            end
            4'b1001: begin // OR
                des_1 = src_1 | src_2;
            end
            
            // Rotações
            4'b1010: begin // RL
                des_1 = rl_des1; des_2 = rl_des2; 
                des_cy = rl_des_cy; des_ac = rl_des_ac; des_ov = rl_des_ov;
            end
            4'b1011: begin // RLC
                des_1 = rlc_des1; des_2 = rlc_des2; 
                des_cy = rlc_des_cy; des_ac = rlc_des_ac; des_ov = rlc_des_ov;
            end
            4'b1100: begin // RR
                des_1 = rr_des1; des_2 = rr_des2; 
                des_cy = rr_des_cy; des_ac = rr_des_ac; des_ov = rr_des_ov;
            end
            4'b1101: begin // RRC
                des_1 = rrc_des1; des_2 = rrc_des2; 
                des_cy = rrc_des_cy; des_ac = rrc_des_ac; des_ov = rrc_des_ov;
            end
            
            // PC Updates
            4'b1110: begin // PCSADD
                des_1 = pcsadd_des1; des_2 = pcsadd_des2; 
                des_cy = pcsadd_des_cy; des_ac = pcsadd_des_ac; des_ov = pcsadd_des_ov;
            end
            4'b1111: begin // PCUADD
                des_1 = pcuadd_des1; des_2 = pcuadd_des2; 
                des_cy = pcuadd_des_cy; des_ac = pcuadd_des_ac; des_ov = pcuadd_des_ov;
            end

            default: begin
                // Mantém os defaults (zeros)
            end
        endcase
    end
endmodule