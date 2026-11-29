`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:22:11 PM
// Design Name: 
// Module Name: ascon_diffusion
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ascon_diffusion(
input wire [63:0]x0,
input wire [63:0]x1,
input wire [63:0]x2,
input wire [63:0]x3,
input wire [63:0]x4,

output wire [63:0]y0,
output wire [63:0]y1,
output wire [63:0]y2,
output wire [63:0]y3,
output wire [63:0]y4
    );
function [63:0] rotr;
    input [63:0]a;
    input integer n;
    begin
        rotr = (a>>n)|(a<<(64-n));
    end
    endfunction
assign y0= x0^rotr(x0,19)^rotr(x0,28);
assign y1= x1^rotr(x1,61)^rotr(x1,39);
assign y2= x2^rotr(x2,1)^rotr(x2,6);
assign y3= x3^rotr(x3,10)^rotr(x3,17);
assign y4= x4^rotr(x4,7)^rotr(x4,41);
endmodule
