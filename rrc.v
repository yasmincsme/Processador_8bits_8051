module rrc (
    input [7:0] src_1,      
    input [7:0] src_2,      
    input src_cy,          
    
    output [7:0] des_1,     
    output [7:0] des_2,    
    output des_cy,          
    output des_ac,         
    output des_ov          
);

    
    assign des_1 = {src_cy, src_1[7:1]};
    assign des_cy = src_1[0]; 
    
    assign des_2 = 8'h00; 
    assign des_ac = 1'b0;
    assign des_ov = 1'b0; 

endmodule
