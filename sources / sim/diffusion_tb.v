module tb_ascon_diffusion;

reg [63:0] x0, x1, x2, x3, x4;
wire [63:0] y0, y1, y2, y3, y4;
ascon_diffusion dut (
    .x0(x0), .x1(x1), .x2(x2), .x3(x3), .x4(x4),
    .y0(y0), .y1(y1), .y2(y2), .y3(y3), .y4(y4)
);
function [63:0] ref_rotr;
    input [63:0] a;
    input integer n;
    begin
        ref_rotr = (a >> n) | (a << (64-n));
    end
endfunction
reg [63:0] exp_y0, exp_y1, exp_y2, exp_y3, exp_y4;
initial begin
    x0 = 64'h0123456789ABCDEF;
    x1 = 64'hFEDCBA9876543210;
    x2 = 64'hAAAAAAAAAAAAAAAA;
    x3 = 64'h5555555555555555;
    x4 = 64'hFFFFFFFF00000000;
 exp_y0 = x0 ^ ref_rotr(x0,19) ^ ref_rotr(x0,28);
exp_y1 = x1 ^ ref_rotr(x1,61) ^ ref_rotr(x1,39);
exp_y2 = x2 ^ ref_rotr(x2,1)  ^ ref_rotr(x2,6);
exp_y3 = x3 ^ ref_rotr(x3,10) ^ ref_rotr(x3,17);
exp_y4 = x4 ^ ref_rotr(x4,7)  ^ ref_rotr(x4,41);
    #1;
   
if ({y0,y1,y2,y3,y4} === {exp_y0,exp_y1,exp_y2,exp_y3,exp_y4})
    $display("PASS: Diffusion outputs match!");
else begin
    $display("FAIL: Diffusion mismatch!");
    $display("Expected: %h", {exp_y0,exp_y1,exp_y2,exp_y3,exp_y4});
    $display("Actual:   %h", {y0,y1,y2,y3,y4});
end
$finish;
end 
endmodule