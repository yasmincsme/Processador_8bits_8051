`timescale 1ns / 1ps

module tb_sub;
	
	reg [7:0] src_1_tb;
	reg [7:0] src_2_tb;

	wire [7:0] des_1_tb;
	wire des_cy_tb;
	wire des_ac_tb;
	wire des_ov_tb;
	
	sub dut (
        .src_1 (src_1_tb),
        .src_2 (src_2_tb),
        .des_1 (des_1_tb),
        .des_cy (des_cy_tb),
        .des_ac (des_ac_tb),
        .des_ov (des_ov_tb)
    );
	 
	initial begin
		$display("------------------------------------------------------------------------------------------------------------------");
		$display(" Tempo | Src_1       | Src_2       | Subtracao (A-B) | Des_1 (Resultado) | CY (A>=B)| AC (Borrow LB) | OV (Overflow)");
		$display("------------------------------------------------------------------------------------------------------------------");

		// 100 - 20 = 80 (0x50).
		src_1_tb = 8'b01100100;
		src_2_tb = 8'b00010100;  
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b        | %b              | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// 20 - 100 = -80 (0xB0 em 2's Comp)
		src_1_tb = 8'b00010100;
		src_2_tb = 8'b01100100;
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b        | %b              | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// 0x15 - 0x06. 5 < 6, Borrow na 4ª posição (AC=1)
		src_1_tb = 8'b00010101;
		src_2_tb = 8'b00000110;
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b        | %b              | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// A (Positivo) - B (Negativo) = Resultado (Negativo). Deve ser Positivo.
		src_1_tb = 8'b01010000; // Positivo
		src_2_tb = 8'b10000000; // Negativo
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b        | %b              | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);
				  
		// Exemplo: 0x80 (-128) - 0x50 (80) = 0x30 (48). OV=1.
		// A (Negativo) - B (Positivo) = Resultado (Positivo). Deve ser Negativo.
		src_1_tb = 8'b10000000; // Negativo
		src_2_tb = 8'b01010000; // Positivo
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b        | %b              | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		#10 $finish;
		end
	
endmodule
	
	