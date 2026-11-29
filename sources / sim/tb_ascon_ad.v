module tb_ascon_ad;

reg clk, rst_n, start, decrypt;
reg [127:0] key, nonce, ad_in, data_in;
reg ad_valid, ad_last, ad_present;
reg [4:0] ad_bytes;

wire [127:0] data_out, tag;
wire busy, done, auth_valid;

integer p8_count;

localparam IDLE = 4'd0;
localparam AD_PROCESS = 4'd2;
localparam MESSAGE_PROCESS = 4'd3;

ascon_aead_top dut (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .decrypt(decrypt),
    .key(key),
    .nonce(nonce),
    .ad_in(ad_in),
    .data_in(data_in),
    .ad_valid(ad_valid),
    .ad_last(ad_last),
    .ad_bytes(ad_bytes),
    .ad_present(ad_present),
    .data_out(data_out),
    .tag(tag),
    .busy(busy),
    .done(done),
    .auth_valid(auth_valid)
);

always #5 clk = ~clk;

// Count p[8] permutation starts
always @(posedge clk) begin
    if (dut.perm_start && dut.perm_rounds == 4'd8)
        p8_count = p8_count + 1;
end

task reset_dut;
begin
    rst_n = 0;
    start = 0;
    ad_valid = 0;
    p8_count = 0;
    repeat (3) @(negedge clk);
    rst_n = 1;
    @(negedge clk);
end
endtask

task run_ad_test;
    input present;
    input [4:0] bytes;
    input [127:0] ad_value;
    input last;
    input integer expected_p8;
begin
    reset_dut();

    ad_present = present;
    ad_bytes = bytes;
    ad_in = ad_value;
    ad_last = last;

    start = 1;
    @(negedge clk);
    start = 0;

    wait (dut.current_state == AD_PROCESS);
    @(negedge clk);

    if (present) begin
        ad_valid = 1;
        @(negedge clk);
        ad_valid = 0;
    end

    wait (dut.current_state == MESSAGE_PROCESS);
    @(negedge clk);

    if (p8_count == expected_p8)
        $display("PASS: AD present=%0d bytes=%0d p8_count=%0d",
                 present, bytes, p8_count);
    else
        $display("FAIL: AD present=%0d bytes=%0d expected=%0d actual=%0d",
                 present, bytes, expected_p8, p8_count);
end
endtask

initial begin
    clk = 0;
    rst_n = 0;
    start = 0;
    decrypt = 0;
    key = 128'h000102030405060708090A0B0C0D0E0F;
    nonce = 128'h101112131415161718191A1B1C1D1E1F;
    ad_in = 0;
    data_in = 0;
    ad_valid = 0;
    ad_last = 0;
    ad_present = 0;
    ad_bytes = 0;
    p8_count = 0;

    // Test 1: Empty AD
    run_ad_test(0, 0, 128'b0, 1, 0);

    // Test 2: Partial final AD block
    run_ad_test(1, 5, 128'h112233445566778899AABBCCDDEEFF00,
                1, 1);

    // Test 3: Full final AD block
    run_ad_test(1, 16, 128'h112233445566778899AABBCCDDEEFF00,
                1, 2);

    $display("AD TESTING COMPLETED");
    $finish;
end

initial begin
    #10000;
    $display("ERROR: Simulation timeout");
    $finish;
end

endmodule