module mul (
    input [7:0] src_1,
    input [7:0] src_2,
    
    output [7:0] des_1,     
    output [7:0] des_2,     
    output des_cy,         
    output des_ac,         
    output des_ov          
);

    wire [15:0] product;

    assign product = src_1 * src_2;

    assign des_1 = product[7:0];  
    assign des_2 = product[15:8];  

    assign des_cy = 1'b0; 
    assign des_ac = 1'b0; 

    assign des_ov = (product > 16'd255) ? 1'b1 : 1'b0; 

endmodule
