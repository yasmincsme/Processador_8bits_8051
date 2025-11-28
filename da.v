module da(
	input [7:0] src_1,
   input src_cy,
	input src_ac,
	
	output [7:0] des_1,
	output des_cy,
	output des_ac,
	output des_ov
);

    wire [8:0] step1_res;   
    wire [8:0] final_res;   
    
    wire adjust_lo;      
    wire adjust_hi;       

    assign adjust_lo = (src_1[3:0] > 4'd9) || (src_ac == 1'b1);
    assign step1_res = adjust_lo ? (src_1 + 8'h06) : {1'b0, src_1};
    assign adjust_hi = (step1_res[7:4] > 4'd9) || (src_cy == 1'b1) || (step1_res[8] == 1'b1);
    assign final_res = adjust_hi ? (step1_res + 8'h60) : step1_res;
 
	 assign des_1  = final_res[7:0]; 
    assign des_cy = final_res[8] | src_cy;
    assign des_ac = 1'b0; 
    assign des_ov = 1'b0;

endmodule