`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:23:05 PM
// Design Name: 
// Module Name: ascon_round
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


module ascon_round(
input wire [63:0]x0,
input wire [63:0]x1,
input wire [63:0]x2,
input wire [63:0]x3,
input wire [63:0]x4,
input wire[7:0] round_constant,

output wire [63:0]y0,
output wire [63:0]y1,
output wire [63:0]y2,
output wire [63:0]y3,
output wire [63:0]y4
    );
 wire [63:0] x2_rc;

assign x2_rc = x2 ^ {56'b0, round_constant};
wire [63:0] s0, s1, s2, s3, s4;
ascon_sbox sbox_inst(
.x0(x0),.x1(x1),.x2(x2_rc),.x3(x3),.x4(x4),
.y0(s0),.y1(s1),.y2(s2),.y3(s3),.y4(s4)
);
ascon_diffusion diff_inst (
    .x0(s0),
    .x1(s1),
    .x2(s2),
    .x3(s3),
    .x4(s4),

    .y0(y0),
    .y1(y1),
    .y2(y2),
    .y3(y3),
    .y4(y4)
);
endmodule
