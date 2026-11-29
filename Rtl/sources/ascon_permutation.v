`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:28:05 PM
// Design Name: 
// Module Name: ascon_permutation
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


module ascon_permutation(
input wire clk,rst_n,start,
input wire  [319:0]state_in,
input wire [3:0] rounds,
output wire [319:0] state_out,
output wire busy,done
    );
    reg [319:0] state_reg;
 reg [3:0] round_count;
 localparam IDLE=1'b0,
           RUN=1'b1;
 reg current_state;
 reg [3:0] total_rounds;
 wire [63:0] round_y0, round_y1, round_y2, round_y3, round_y4;
wire [7:0] round_constant;
ascon_round round_inst(
 .x0(state_reg[63:0]),
 .x1(state_reg[127:64]),
 .x2(state_reg[191:128]),
 .x3(state_reg[255:192]),
 .x4(state_reg[319:256]),
 .round_constant(round_constant),
 .y0(round_y0),
    .y1(round_y1),
    .y2(round_y2),
    .y3(round_y3),
    .y4(round_y4)
    );
    function [7:0] get_round_constant;
    input [3:0] index;
    begin
        case(index)
            0:  get_round_constant = 8'h3C;
            1:  get_round_constant = 8'h2D;
            2:  get_round_constant = 8'h1E;
            3:  get_round_constant = 8'h0F;
            4:  get_round_constant = 8'hF0;
            5:  get_round_constant = 8'hE1;
            6:  get_round_constant = 8'hD2;
            7:  get_round_constant = 8'hC3;
            8:  get_round_constant = 8'hB4;
            9:  get_round_constant = 8'hA5;
            10: get_round_constant = 8'h96;
            11: get_round_constant = 8'h87;
            12: get_round_constant = 8'h78;
            13: get_round_constant = 8'h69;
            14: get_round_constant = 8'h5A;
            15: get_round_constant = 8'h4B;
            default: get_round_constant = 8'h00;
        endcase
    end
endfunction

assign round_constant = get_round_constant(16 - total_rounds + round_count);
assign state_out = state_reg;
assign busy = (current_state == RUN);
reg done_reg;
assign done=done_reg;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        state_reg<=320'b0;
        round_count<=4'd0;
        total_rounds<=4'd0;
        current_state<=IDLE;
        done_reg<=1'b0;
       end
       else begin 
        done_reg<=1'b0;
        case(current_state)
            IDLE: begin
                if(start &&(rounds == 4'd8 || rounds == 4'd12)) begin
                state_reg <= state_in;
                total_rounds <= rounds;
                round_count <= 4'd0;
                current_state <= RUN;
                end
              end
             RUN: begin
             state_reg <= {round_y4, round_y3, round_y2, round_y1, round_y0};
             if(round_count == total_rounds-1'b1) begin
             current_state<=IDLE;
             done_reg<=1'b1;
             end
             else begin 
             round_count<= round_count+1'b1;
             end
           end
         endcase
       end
     end    
endmodule
