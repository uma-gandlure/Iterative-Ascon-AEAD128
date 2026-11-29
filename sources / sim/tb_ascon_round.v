module tb_ascon_round;

reg [63:0] x0, x1, x2, x3, x4;
reg [7:0] round_constant;

wire [63:0] y0, y1, y2, y3, y4;

// Expected outputs
reg [63:0] exp_y0, exp_y1, exp_y2, exp_y3, exp_y4;

// Intermediate reference state
reg [63:0] r0, r1, r2, r3, r4;

reg [4:0] temp;
integer i;

// DUT instantiation
ascon_round dut (
    .x0(x0), .x1(x1), .x2(x2), .x3(x3), .x4(x4),
    .round_constant(round_constant),
    .y0(y0), .y1(y1), .y2(y2), .y3(y3), .y4(y4)
);

// Reference S-box lookup
function [4:0] sbox_ref;
    input [4:0] a;
    begin
        case(a)
            5'h00: sbox_ref = 5'h04;
            5'h01: sbox_ref = 5'h0B;
            5'h02: sbox_ref = 5'h1F;
            5'h03: sbox_ref = 5'h14;
            5'h04: sbox_ref = 5'h1A;
            5'h05: sbox_ref = 5'h15;
            5'h06: sbox_ref = 5'h09;
            5'h07: sbox_ref = 5'h02;
            5'h08: sbox_ref = 5'h1B;
            5'h09: sbox_ref = 5'h05;
            5'h0A: sbox_ref = 5'h08;
            5'h0B: sbox_ref = 5'h12;
            5'h0C: sbox_ref = 5'h1D;
            5'h0D: sbox_ref = 5'h03;
            5'h0E: sbox_ref = 5'h06;
            5'h0F: sbox_ref = 5'h1C;
            5'h10: sbox_ref = 5'h1E;
            5'h11: sbox_ref = 5'h13;
            5'h12: sbox_ref = 5'h07;
            5'h13: sbox_ref = 5'h0E;
            5'h14: sbox_ref = 5'h00;
            5'h15: sbox_ref = 5'h0D;
            5'h16: sbox_ref = 5'h11;
            5'h17: sbox_ref = 5'h18;
            5'h18: sbox_ref = 5'h10;
            5'h19: sbox_ref = 5'h0C;
            5'h1A: sbox_ref = 5'h01;
            5'h1B: sbox_ref = 5'h19;
            5'h1C: sbox_ref = 5'h16;
            5'h1D: sbox_ref = 5'h0A;
            5'h1E: sbox_ref = 5'h0F;
            5'h1F: sbox_ref = 5'h17;
        endcase
    end
endfunction

// Reference rotate-right function
function [63:0] ref_rotr;
    input [63:0] a;
    input integer n;
    begin
        ref_rotr = (a >> n) | (a << (64-n));
    end
endfunction

initial begin

    // Test inputs
    x0 = 64'h0123456789ABCDEF;
    x1 = 64'hFEDCBA9876543210;
    x2 = 64'hAAAAAAAAAAAAAAAA;
    x3 = 64'h5555555555555555;
    x4 = 64'hFFFFFFFF00000000;

    round_constant = 8'hF0;

    // Stage 1: Round constant addition
    r0 = x0;
    r1 = x1;
    r2 = x2 ^ {56'b0, round_constant};
    r3 = x3;
    r4 = x4;

    // Stage 2: Reference S-box
    for (i = 0; i < 64; i = i + 1) begin
        temp = sbox_ref({r0[i],r1[i],r2[i],r3[i],r4[i]});

        r0[i] = temp[4];
        r1[i] = temp[3];
        r2[i] = temp[2];
        r3[i] = temp[1];
        r4[i] = temp[0];
    end

    // Stage 3: Reference diffusion
    exp_y0 = r0 ^ ref_rotr(r0,19) ^ ref_rotr(r0,28);
    exp_y1 = r1 ^ ref_rotr(r1,61) ^ ref_rotr(r1,39);
    exp_y2 = r2 ^ ref_rotr(r2,1)  ^ ref_rotr(r2,6);
    exp_y3 = r3 ^ ref_rotr(r3,10) ^ ref_rotr(r3,17);
    exp_y4 = r4 ^ ref_rotr(r4,7)  ^ ref_rotr(r4,41);

    // Allow DUT outputs to settle
    #1;

    // Compare expected and actual outputs
    if ({y0,y1,y2,y3,y4} ===
        {exp_y0,exp_y1,exp_y2,exp_y3,exp_y4}) begin

        $display("PASS: ASCON round outputs match!");
    end
    else begin
        $display("FAIL: ASCON round mismatch!");

        $display("Expected: %h",
            {exp_y0,exp_y1,exp_y2,exp_y3,exp_y4});

        $display("Actual:   %h",
            {y0,y1,y2,y3,y4});
    end

    $finish;
end

endmodule
