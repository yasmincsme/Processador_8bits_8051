module add(
	input [7:0] src_1,
	input [7:0] src_2,

	output [7:0] des_1,     
	output des_cy,          
	output des_ac,         
	output des_ov
);

	wire [8:0] sum_full;
	wire C_out_3; 
	wire C_out_6; 
	wire C_out_7; 
	
	assign sum_full = {1'b0, src_1} + {1'b0, src_2};
	assign des_1 = sum_full[7:0];
	
	assign C_out_3 = (src_1[3:0] + src_2[3:0]) > 4'hF;
	assign C_out_7 = sum_full[8];	
	wire C_out_4 = C_out_3;
	wire C_out_5 = (src_1[4] & src_2[4]) | (src_1[4] & C_out_4) | (src_2[4] & C_out_4);
	assign C_out_6 = (src_1[6] & src_2[6]) | (src_1[6] & C_out_5) | (src_2[6] & C_out_5);
	
	assign des_cy = C_out_7;
	assign des_ac = C_out_3;
	assign des_ov = C_out_6 ^ C_out_7;
	
endmodule
