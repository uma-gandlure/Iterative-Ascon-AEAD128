module tb_ascon_init;

reg clk, rst_n, start, decrypt;
reg [127:0] key, nonce;
reg [127:0] ad_in, data_in;
reg ad_valid, ad_last;
reg [4:0] ad_bytes;

wire [127:0] data_out, tag;
wire busy, done, auth_valid;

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
    .data_out(data_out),
    .tag(tag),
    .busy(busy),
    .done(done),
    .auth_valid(auth_valid)
);

always #5 clk = ~clk;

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
    ad_bytes = 0;

    #20;
    rst_n = 1;

    @(negedge clk);
    start = 1;

    @(negedge clk);
    start = 0;

    wait(dut.current_state == dut.AD_PROCESS);
    #1;

    $display("Initialization completed.");
    $display("State after initialization = %h", dut.state_reg);

    $finish;
end

endmodule