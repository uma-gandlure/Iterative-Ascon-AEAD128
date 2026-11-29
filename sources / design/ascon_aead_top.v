`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:32:36 PM
// Design Name: 
// Module Name: ascon_aead_top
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


module ascon_aead_top(
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire decrypt,
    input wire [127:0] key,
    input wire [127:0] nonce,
    input wire [127:0] ad_in,
    input wire [127:0] data_in,
    input wire ad_valid,
    input wire ad_last,
    input wire [4:0] ad_bytes,
    input wire data_valid,
    input wire data_present,
    input wire [4:0] data_bytes,
    input wire ad_present,
    input wire data_last,
    input wire [127:0] tag_in,
    output wire data_ready,
    output wire data_out_valid,
    output wire [127:0] data_out,
    output wire [127:0] tag,
    output wire busy,
    output wire done,
    output wire auth_valid
    );
    localparam [63:0] ASCON_IV = 64'h00001000808C0001;
    reg [319:0] state_reg;
    localparam IDLE = 4'd0,
           INITIALIZE = 4'd1,
           AD_PROCESS = 4'd2,
           MESSAGE_PROCESS = 4'd3,
           FINALIZE = 4'd4,
           DONE = 4'd5,
           WAIT_INIT= 4'd6,
           RUN_INIT= 4'd7,
           POST_INIT= 4'd8,
           WAIT_AD = 4'd9,
           RUN_AD  = 4'd10,
           AD_DOMAIN = 4'd11,
           AD_PAD = 4'd12,
           WAIT_MSG = 4'd13,
            RUN_MSG  = 4'd14,
            MSG_PAD  = 4'd15;
     localparam WAIT_FINAL = 5'd16;
        localparam RUN_FINAL = 5'd17;
        localparam TAG_GENERATE = 5'd18;
reg [4:0] current_state;
reg perm_start;
wire perm_busy;
wire perm_done;
reg [127:0] padded_ad;
reg [3:0] perm_rounds;
reg ad_last_pending;
reg ad_padding_pending;
wire [319:0] perm_state_out;
reg [127:0] padded_data;
reg [127:0] ciphertext_reg;
reg [4:0] data_length;
reg data_padding_pending;
reg [127:0] key_reg;
reg [127:0] nonce_reg;
reg [127:0] tag_reg;
assign tag = tag_reg;
reg data_out_valid_reg;
assign data_ready = (current_state == MESSAGE_PROCESS) &&
                    data_present;
ascon_permutation perm_inst (
    .clk(clk),
    .rst_n(rst_n),
    .start(perm_start),
    .state_in(state_reg),
    .rounds(perm_rounds),
    .state_out(perm_state_out),
    .busy(perm_busy),
    .done(perm_done)
);
function [127:0] pad_ad;
    input [127:0] data;
    input [4:0] bytes;
    integer i;
    begin
        pad_ad = 128'b0;

        for (i = 0; i < 16; i = i + 1) begin
            if (i < bytes)
                pad_ad[i*8 +: 8] = data[i*8 +: 8];
        end

        if (bytes < 16)
            pad_ad[bytes*8] = 1'b1;
    end
endfunction
function [127:0] pad_data;
    input [127:0] data;
    input [4:0] bytes;
    integer i;
    begin
        pad_data = 128'b0;

        for (i = 0; i < 16; i = i + 1) begin
            if (i < bytes)
                pad_data[i*8 +: 8] = data[i*8 +: 8];
        end

        if (bytes < 16)
            pad_data[bytes*8] = 1'b1;
    end
endfunction

function [127:0] mask_data;
    input [127:0] data;
    input [4:0] bytes;
    integer i;
    begin
        mask_data = 128'b0;

        for (i = 0; i < 16; i = i + 1) begin
            if (i < bytes)
                mask_data[i*8 +: 8] = data[i*8 +: 8];
        end
    end
endfunction
function [127:0] decrypt_partial_state;
    input [127:0] old_state;
    input [127:0] cipher;
    input [4:0] bytes;
    integer i;
    begin
        decrypt_partial_state = old_state;

        for (i = 0; i < 16; i = i + 1) begin
            if (i < bytes)
                decrypt_partial_state[i*8 +: 8] =
                    cipher[i*8 +: 8];
        end

        decrypt_partial_state[bytes*8] =
            ~decrypt_partial_state[bytes*8];
    end
endfunction
function [63:0] byte_reverse64;
    input [63:0] x;
    begin
        byte_reverse64 = {
            x[7:0],   x[15:8],
            x[23:16], x[31:24],
            x[39:32], x[47:40],
            x[55:48], x[63:56]
        };
    end
endfunction

wire [63:0] key_word0, key_word1;
wire [63:0] nonce_word0, nonce_word1;

assign key_word0   = byte_reverse64(key_reg[127:64]);
assign key_word1   = byte_reverse64(key_reg[63:0]);

assign nonce_word0 = byte_reverse64(nonce_reg[127:64]);
assign nonce_word1 = byte_reverse64(nonce_reg[63:0]);

always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state_reg<=320'b0;
        perm_rounds<=4'd0;
        perm_start<=1'b0;
        padded_ad <= 128'b0;
        ad_last_pending <= 1'b0;
        ad_padding_pending <= 1'b0;
        padded_data <= 128'b0;
        ciphertext_reg <= 128'b0;
        data_length <= 5'd0;
        data_padding_pending <= 1'b0;
        key_reg <= 128'b0;
        nonce_reg <= 128'b0;
        tag_reg <= 128'b0;
        data_out_valid_reg <= 1'b0;
        current_state<=IDLE;
     end
     else begin
     perm_start <= 1'b0;
     data_out_valid_reg <= 1'b0;
        case(current_state)
          IDLE: begin
                if (start) begin
                    key_reg <= key;
                    nonce_reg <= nonce;
                    tag_reg <= 128'b0;
                    ciphertext_reg <= 128'b0;
                    current_state <= INITIALIZE;
                end
            end
            INITIALIZE: begin 
               state_reg <= {
                nonce_word1,
                nonce_word0,
                key_word1,
                key_word0,
                ASCON_IV
            };
                          padded_data <= 128'b0;
                ciphertext_reg <= 128'b0;
                data_length <= 5'd0;
                data_padding_pending <= 1'b0;
                perm_rounds <= 4'd12;
                ad_last_pending <= 1'b0;
                ad_padding_pending <= 1'b0;
                padded_ad <= 128'b0;
                current_state <= WAIT_INIT;    
            end
            WAIT_INIT: begin
        
                perm_start<=1'b1;
                current_state<= RUN_INIT;
                
             end
              RUN_INIT: begin
                        if (perm_done) begin
                            state_reg <= perm_state_out;
                            current_state <= POST_INIT;
                        end     
             end
             POST_INIT: begin
           state_reg[255:192] <=
    state_reg[255:192] ^ key_word0;

state_reg[319:256] <=
    state_reg[319:256] ^ key_word1;
        
            current_state <= AD_PROCESS;
        end
                     
            
                           
                AD_PROCESS: begin
                    if (!ad_present) begin
                        current_state <= AD_DOMAIN;
                    end
                    else if (ad_valid &&
                             ad_bytes >= 5'd1 && ad_bytes <= 5'd16) begin
                
                        if (ad_last) begin
                            if (ad_bytes < 5'd16) begin
                                // Final partial AD block
                                state_reg[127:0] <=
                                    state_reg[127:0] ^ pad_ad(ad_in, ad_bytes);
                
                                ad_last_pending <= 1'b1;
                                ad_padding_pending <= 1'b0;
                
                                perm_rounds <= 4'd8;
                                current_state <= WAIT_AD;
                            end
                            else begin
                                // Final full AD block
                                state_reg[127:0] <= state_reg[127:0] ^ ad_in;
                
                                padded_ad <= 128'h1;
                                ad_padding_pending <= 1'b1;
                                ad_last_pending <= 1'b0;
                
                                perm_rounds <= 4'd8;
                                current_state <= WAIT_AD;
                            end
                        end
                        else if (ad_bytes == 5'd16) begin
                            // Non-final full AD block
                            state_reg[127:0] <= state_reg[127:0] ^ ad_in;
                
                            ad_padding_pending <= 1'b0;
                            ad_last_pending <= 1'b0;
                
                            perm_rounds <= 4'd8;
                            current_state <= WAIT_AD;
                        end
                    end
                end
                
                WAIT_AD: begin
                    perm_start <= 1'b1;
                    current_state <= RUN_AD;
                end
                
                RUN_AD: begin
                    if (perm_done) begin
                        state_reg <= perm_state_out;
                
                        if (ad_padding_pending)
                            current_state <= AD_PAD;
                        else if (ad_last_pending)
                            current_state <= AD_DOMAIN;
                        else
                            current_state <= AD_PROCESS;
                    end
                end
                
                AD_PAD: begin
                    // Padding after a final full AD block
                    state_reg[127:0] <= state_reg[127:0] ^ padded_ad;
                
                    ad_padding_pending <= 1'b0;
                    ad_last_pending <= 1'b1;
                
                    // Execute p[8] after the padding block
                    perm_rounds <= 4'd8;
                    current_state <= WAIT_AD;
                end


                      AD_DOMAIN: begin
                        state_reg[319] <= ~state_reg[319];
                        current_state <= MESSAGE_PROCESS;
                    end
   MESSAGE_PROCESS: begin
    if (!data_present) begin
        // Empty message
        ciphertext_reg <= 128'b0;
        state_reg[127:0] <= state_reg[127:0] ^ 128'h1;
        current_state <= FINALIZE;
    end

    else if (data_valid && data_ready &&
             (data_bytes >= 5'd1 && data_bytes <= 5'd16) &&
             ((data_bytes == 5'd16) || data_last)) begin

        data_length <= data_bytes;

        if (!decrypt) begin
            // =========================
            // ENCRYPTION
            // =========================

            if (data_bytes < 5'd16) begin
                // Final partial plaintext block
                padded_data <= pad_data(data_in, data_bytes);

                state_reg[127:0] <=
                    state_reg[127:0] ^
                    pad_data(data_in, data_bytes);

                ciphertext_reg <=
                    mask_data(state_reg[127:0] ^ data_in,
                              data_bytes);

                data_out_valid_reg <= 1'b1;
                current_state <= FINALIZE;
            end
            else begin
                // Full plaintext block
                ciphertext_reg <= state_reg[127:0] ^ data_in;

                state_reg[127:0] <=
                    state_reg[127:0] ^ data_in;

                data_out_valid_reg <= 1'b1;

                data_padding_pending <= data_last;
                perm_rounds <= 4'd8;
                current_state <= WAIT_MSG;
            end
        end

        else begin
            // =========================
            // DECRYPTION
            // =========================

            if (data_bytes < 5'd16) begin
                // Final partial ciphertext block
                ciphertext_reg <=
                    mask_data(state_reg[127:0] ^ data_in,
                              data_bytes);

                state_reg[127:0] <=
                    decrypt_partial_state(
                        state_reg[127:0],
                        data_in,
                        data_bytes
                    );

                data_out_valid_reg <= 1'b1;
                current_state <= FINALIZE;
            end
            else begin
                // Full ciphertext block
                ciphertext_reg <= state_reg[127:0] ^ data_in;

                // Replace rate with received ciphertext
                state_reg[127:0] <= data_in;

                data_out_valid_reg <= 1'b1;

                data_padding_pending <= data_last;
                perm_rounds <= 4'd8;
                current_state <= WAIT_MSG;
            end
        end
    end
end

    WAIT_MSG: begin
        perm_start <= 1'b1;
        current_state <= RUN_MSG;
    end
    
    RUN_MSG: begin
        if (perm_done) begin
            state_reg <= perm_state_out;
    
            if (data_padding_pending)
                current_state <= MSG_PAD;
            else
                current_state <= MESSAGE_PROCESS;
        end
    end
    
    MSG_PAD: begin
        // Padding after the final full message block
        state_reg[127:0] <= state_reg[127:0] ^ 128'h1;
    
        data_padding_pending <= 1'b0;
        current_state <= FINALIZE;
    end
        FINALIZE: begin
  
    state_reg[191:128] <=
    state_reg[191:128] ^ key_word0;

state_reg[255:192] <=
    state_reg[255:192] ^ key_word1;

    perm_rounds <= 4'd12;
    current_state <= WAIT_FINAL;
end

            WAIT_FINAL: begin
                perm_start <= 1'b1;
                current_state <= RUN_FINAL;
            end
            
            RUN_FINAL: begin
                if (perm_done) begin
                    state_reg <= perm_state_out;
                    current_state <= TAG_GENERATE;
                end
            end
            
        TAG_GENERATE: begin
    tag_reg <= {
        byte_reverse64(
            state_reg[255:192] ^ key_word0
        ),
        byte_reverse64(
            state_reg[319:256] ^ key_word1
        )
    };

    current_state <= DONE;
end
        
            DONE: begin
            current_state <= IDLE;
        end 
               default: begin
                current_state <= IDLE;
                end 
      endcase
     end      
end

assign data_out =
    (!decrypt || (done && auth_valid))
    ? ciphertext_reg
    : 128'b0;

assign data_out_valid =
    decrypt
    ? (done && auth_valid && (data_length != 5'd0))
    : data_out_valid_reg;

assign busy = (current_state != IDLE) &&
              (current_state != DONE);

assign done = (current_state == DONE);
assign auth_valid = decrypt && done && (tag_reg == tag_in);
endmodule
