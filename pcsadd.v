module pcsadd (
    input [7:0] src_1,      
    input [7:0] src_2,    
    input [7:0] src_3,      
    input src_cy,          
    input src_ac,         
    
    output [7:0] des_1,     
    output [7:0] des_2,     
    output des_cy,        
    output des_ac,          
    output des_ov          
);

    
    wire [15:0] signed_offset = { {8{src_3[7]}}, src_3 };  
    wire [15:0] pc_in = {src_2, src_1};   
    wire [15:0] pc_sum = pc_in + signed_offset;
    
    assign des_2 = pc_sum[15:8];
    assign des_1 = pc_sum[7:0];
    
    assign des_cy = 1'b0; 
    assign des_ac = 1'b0; 
    assign des_ov = 1'b0; 

endmodule