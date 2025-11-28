module div (
    input [7:0] src_1,      // Dividendo (A)
    input [7:0] src_2,      // Divisor (B)
    
    output reg [7:0] des_1, // Quociente (vai para A)
    output reg [7:0] des_2, // Resto (vai para B)
    output des_cy,          
    output des_ac,          
    output reg des_ov     
);

    assign des_cy = 1'b0;
    assign des_ac = 1'b0;

    always @(*) begin
        if (src_2 == 8'h00) begin
            des_1 = 8'hFF; 
            des_2 = 8'h00;
            des_ov = 1'b1; 
        end else begin
            des_1 = src_1 / src_2; 
            des_2 = src_1 % src_2; 
            des_ov = 1'b0;       
        end
    end

endmodule