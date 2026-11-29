module tb_ascon_permutation;

reg clk, rst_n, start;
reg [319:0] state_in;
reg [3:0] rounds;

wire [319:0] state_out;
wire busy, done;

ascon_permutation dut (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .state_in(state_in),
    .rounds(rounds),
    .state_out(state_out),
    .busy(busy),
    .done(done)
);

// Clock generation
always #5 clk = ~clk;

initial begin

    clk = 0;
    rst_n = 0;
    start = 0;
    rounds = 0;
    state_in = 320'h0123456789ABCDEF;

    // Reset
    #20;
    rst_n = 1;

    // Test 1: p[8]
    @(negedge clk);
    rounds = 8;
    start = 1;

    @(negedge clk);
    start = 0;

    wait(done == 1);
    #1;

    if (busy == 0 && (^state_out !== 1'bx))
        $display("PASS: p[8] completed. Output = %h", state_out);
    else
        $display("FAIL: p[8]");

    // Test 2: p[12]
    @(negedge clk);
    rounds = 12;
    start = 1;

    @(negedge clk);
    start = 0;

    wait(done == 1);
    #1;

    if (busy == 0 && (^state_out !== 1'bx))
        $display("PASS: p[12] completed. Output = %h", state_out);
    else
        $display("FAIL: p[12]");

    #20;
    $finish;
    if (state_out === 320'hB6019867C1B3B5EE80E7BEF8F5A5982B56901DD760D4E005345FA66D3F6A522AC1C8AC8329ADFA6D)
    $display("PASS: p[8] reference matched");
else
    $display("FAIL: p[8] reference mismatch");
 if (state_out === 320'hAC89DFFB250362031C7E390287DFC8691004046AC9109FB16FD29A015181361764FEA74491BB4495)
    $display("PASS: p[12] reference matched");
else
    $display("FAIL: p[12] reference mismatch");

end

endmodule
