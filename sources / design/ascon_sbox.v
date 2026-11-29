`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:20:34 PM
// Design Name: 
// Module Name: ascon_sbox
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

module ascon_sbox(
    input  wire [63:0] x0,
    input  wire [63:0] x1,
    input  wire [63:0] x2,
    input  wire [63:0] x3,
    input  wire [63:0] x4,

    output wire [63:0] y0,
    output wire [63:0] y1,
    output wire [63:0] y2,
    output wire [63:0] y3,
    output wire [63:0] y4
    );
    assign y0= (x4 & x1) ^ x3 ^ (x2 & x1) ^ x2 ^ (x1 & x0) ^ x1 ^ x0;
    assign y1= x4^(x3&x2)^(x3&x1)^x3^(x2&x1)^x2^x1^x0;
   assign  y2 = (x4 & x3) ^ x4 ^ x2 ^ x1^64'hFFFFFFFFFFFFFFFF;
    assign y3= (x4&x0)^x4^(x3&x0)^x3^x2^x1^x0;
    assign y4= (x4&x1)^x4^x3^(x1&x0)^x1;
endmodule
