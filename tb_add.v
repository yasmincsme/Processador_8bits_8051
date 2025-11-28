`timescale 1ns / 1ps

module tb_add;
    
	reg [7:0] src_1_tb;
	reg [7:0] src_2_tb;

	wire [7:0] des_1_tb;
	wire des_cy_tb;
	wire des_ac_tb;
	wire des_ov_tb;

	add dut (
	  .src_1 (src_1_tb),
	  .src_2 (src_2_tb),
	  .des_1 (des_1_tb),
	  .des_cy (des_cy_tb),
	  .des_ac (des_ac_tb),
	  .des_ov (des_ov_tb)
	);
 
	initial begin
		$display("--------------------------------------------------------------------------------------------------------------------------");
		$display(" Tempo | Src_1 (Bin) | Src_2 (Bin) | Adicao (A+B)    | Des_1 (Bin)       | CY | AC | OV");
		$display("--------------------------------------------------------------------------------------------------------------------------");

		// 10 + 20 = 30 (00011110)
		src_1_tb = 8'b00001010;  
      src_2_tb = 8'b00001010; 
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b  | %b  | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// 0x1F + 0x01 = 0x20. (C=0, AC=1, OV=0)
		src_1_tb = 8'b00011111;  
      src_2_tb = 8'b00000001;  
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b  | %b  | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// 0x80 + 0x80 = 0x100. (C=1, AC=0, OV=0)
		src_1_tb = 8'b10000000; 
		src_2_tb = 8'b10000000;  
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b  | %b  | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		// 0x50 + 0x50 = 0xA0. (C=0, AC=0, OV=1)
		src_1_tb = 8'b01010000; 
		src_2_tb = 8'b01010000; 
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b  | %b  | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);
				  
		// 0x80 + 0xE0 = 0x60. (C=1, AC=0, OV=1)
		src_1_tb = 8'b10000000; 
		src_2_tb = 8'b11100000; 
		#10;
		$display("%4dns | 0x%b  | 0x%b  | 0x%b      | 0x%b        | %b  | %b  | %b", 
				  $time, src_1_tb, src_2_tb, src_1_tb - src_2_tb, des_1_tb, des_cy_tb, des_ac_tb, des_ov_tb);

		#10 $finish;
	end
    
endmodule
