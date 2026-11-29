
module tb_ascon_aead_top;

    reg clk, rst_n, start, decrypt;

    reg [127:0] key, nonce;
    reg [127:0] ad_in, data_in;

    reg ad_valid, ad_last;
    reg [4:0] ad_bytes;
    reg ad_present;

    reg data_valid, data_present, data_last;
    reg [4:0] data_bytes;

    reg [127:0] tag_in;

    wire data_ready, data_out_valid;
    wire [127:0] data_out, tag;
    wire busy, done, auth_valid;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    ascon_aead_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .decrypt(decrypt),

        .key(key),
        .nonce(nonce),

        .ad_in(ad_in),
        .ad_valid(ad_valid),
        .ad_last(ad_last),
        .ad_bytes(ad_bytes),
        .ad_present(ad_present),

        .data_in(data_in),
        .data_valid(data_valid),
        .data_present(data_present),
        .data_bytes(data_bytes),
        .data_last(data_last),

        .tag_in(tag_in),

        .data_ready(data_ready),
        .data_out_valid(data_out_valid),
        .data_out(data_out),
        .tag(tag),

        .busy(busy),
        .done(done),
        .auth_valid(auth_valid)
    );

    // Clock generation: 100 MHz
    always #5 clk = ~clk;


    // =====================================================
    // TASK: RUN ONE ENCRYPTION TEST
    // =====================================================

    task run_test;

        input integer test_number;
        input [255:0] test_name;

        input [127:0] ad_value;
        input [4:0] ad_length;
        input ad_enable;

        input [127:0] msg_value;
        input [4:0] msg_length;
        input msg_enable;

        input [127:0] expected_cipher;
        input [127:0] expected_tag;
        input [127:0] cipher_mask;

        begin
$display("DEBUG: Waiting for AD_PROCESS");
            // Reset DUT
            rst_n = 0;
            start = 0;
            decrypt = 0;

            key   = 128'h000102030405060708090A0B0C0D0E0F;
            nonce = 128'h101112131415161718191A1B1C1D1E1F;

            ad_in = ad_value;
            ad_present = ad_enable;
            ad_valid = 0;
            ad_last = 0;
            ad_bytes = 0;

            data_in = msg_value;
            data_present = msg_enable;
            data_valid = 0;
            data_last = 0;
            data_bytes = 0;

            tag_in = 0;

            repeat(2) @(negedge clk);

            rst_n = 1;

            // Start encryption
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Supply associated data
            if (ad_enable) begin

                wait(dut.current_state == 5'd2);
                $display("DEBUG: AD_PROCESS reached");

                @(negedge clk);
                ad_valid = 1;
                ad_last = 1;
                ad_bytes = ad_length;

                @(negedge clk);
                ad_valid = 0;
                ad_last = 0;
$display("DEBUG: AD input supplied");
            end

            // Wait until message processing
            wait(dut.current_state == 5'd3);
$display("DEBUG: MESSAGE_PROCESS reached");
            // Supply plaintext
            if (msg_enable) begin

                @(negedge clk);
                data_valid = 1;
                data_last = 1;
                data_bytes = msg_length;

                @(negedge clk);
                data_valid = 0;
                data_last = 0;

            end
$display("DEBUG: Waiting for DONE");
            // Wait for encryption completion
            wait(done == 1'b1);
            #1;

            // Display results
            $display("\n");
            $display("==============================================");
            $display("TEST %0d: %0s", test_number, test_name);
            $display("==============================================");

            $display("AD Present       : %0d", ad_enable);
            $display("AD Bytes         : %0d", ad_length);
            $display("Message Present  : %0d", msg_enable);
            $display("Message Bytes    : %0d", msg_length);

            $display("----------------------------------------------");
            $display("Expected Cipher  : %032h", expected_cipher);
            $display("Actual Cipher    : %032h", data_out);

            $display("----------------------------------------------");
            $display("Expected Tag     : %032h", expected_tag);
            $display("Actual Tag       : %032h", tag);

            $display("----------------------------------------------");

            // Compare ciphertext and tag
            if ((tag === expected_tag) &&
                ((data_out & cipher_mask) ===
                 (expected_cipher & cipher_mask))) begin

                $display("RESULT           : PASS");
                pass_count = pass_count + 1;

            end
            else begin

                $display("RESULT           : FAIL");
                fail_count = fail_count + 1;

            end

            $display("==============================================");

        end

    endtask


    // =====================================================
    // MAIN TEST SEQUENCE
    // =====================================================

    initial begin

        clk = 0;
        rst_n = 0;

        pass_count = 0;
        fail_count = 0;

        // -------------------------------------------------
        // TEST 1: Empty AD + Empty Plaintext
        // -------------------------------------------------

        run_test(
            1,
            "Empty AD + Empty Plaintext",

            128'h0, 5'd0, 1'b0,

            128'h0, 5'd0, 1'b0,

            128'h0,
            128'h4F9C278211BEC9316BF68F46EE8B2EC6,
            128'h0
        );


        // -------------------------------------------------
        // TEST 2: Partial AD (3 bytes) + Empty Plaintext
        // -------------------------------------------------

        run_test(
            2,
            "Partial AD (3 bytes) + Empty Plaintext",

            128'h00000000000000000000000000323130,
            5'd3, 1'b1,

            128'h0, 5'd0, 1'b0,

            128'h0,
            128'hD127CF7D2CD4DA8930616C70B3619F42,
            128'h0
        );


        // -------------------------------------------------
        // TEST 3: Full AD (16 bytes) + Empty Plaintext
        // -------------------------------------------------

        run_test(
            3,
            "Full AD (16 bytes) + Empty Plaintext",

            128'h3F3E3D3C3B3A39383736353433323130,
            5'd16, 1'b1,

            128'h0, 5'd0, 1'b0,

            128'h0,
            128'hE4230CDB8330EE9DC0CFD7C7B346E6DC,
            128'h0
        );


        // -------------------------------------------------
        // TEST 4: Empty AD + Partial Plaintext (1 byte)
        // -------------------------------------------------

        run_test(
            4,
            "Empty AD + Partial Plaintext (1 byte)",

            128'h0, 5'd0, 1'b0,

            128'h20, 5'd1, 1'b1,

            128'h000000000000000000000000000000E8,
            128'hDD576ABA1CD3E6FC704DE02AEDB79588,
            128'h000000000000000000000000000000FF
        );


        // -------------------------------------------------
        // TEST 5: Empty AD + Full Plaintext (16 bytes)
        // -------------------------------------------------

        run_test(
            5,
            "Empty AD + Full Plaintext (16 bytes)",

            128'h0, 5'd0, 1'b0,

            128'h2F2E2D2C2B2A29282726252423222120,
            5'd16, 1'b1,

            128'hBBA297383172E8E3EAC56C24EEDEC3E8,
            128'h9EAA915C9DD3245D77048F24D46D27A7,
            128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
        );


        // -------------------------------------------------
        // TEST 6: Partial AD (3 bytes) + Partial PT (1 byte)
        // -------------------------------------------------

        run_test(
            6,
            "Partial AD (3 bytes) + Partial Plaintext (1 byte)",

            128'h00000000000000000000000000323130,
            5'd3, 1'b1,

            128'h20, 5'd1, 1'b1,

            128'h00000000000000000000000000000066,
            128'h45B6BE39CDFAAB037BC4FE19676FF139,
            128'h000000000000000000000000000000FF
        );


        // -------------------------------------------------
        // FINAL SUMMARY
        // -------------------------------------------------

        $display("\n");
        $display("**********************************************");
        $display("              FINAL TEST SUMMARY");
        $display("**********************************************");

        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);

        if (fail_count == 0)
            $display("OVERALL RESULT: ALL TESTS PASSED");
        else
            $display("OVERALL RESULT: SOME TESTS FAILED");

        $display("**********************************************");

        #20;
        $finish;

    end
    reg [4:0] previous_state;

initial previous_state = 5'd31;

always @(posedge clk) begin
    if (rst_n && dut.current_state != previous_state) begin
        $display("TIME=%0t | FSM STATE: %0d",
                 $time, dut.current_state);
        previous_state = dut.current_state;
    end
end


    // Simulation timeout protection
    initial begin

        #100000;

        $display("ERROR: Simulation timeout!");
        $finish;

    end

endmodule