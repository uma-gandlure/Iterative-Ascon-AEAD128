
module tb_ascon_decrypt;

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

    // DUT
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

    // 100 MHz clock
    always #5 clk = ~clk;


    // =====================================================
    // DECRYPTION TEST TASK
    // =====================================================

    task run_decrypt_test;

        input integer test_number;
        input [255:0] test_name;

        input [127:0] ad_value;
        input [4:0] ad_length;
        input ad_enable;

        input [127:0] cipher_value;
        input [4:0] msg_length;
        input msg_enable;

        input [127:0] expected_plain;
        input [127:0] expected_tag;
        input [127:0] supplied_tag;
        input [127:0] plain_mask;

        input expected_auth;
        input check_computed_tag;
        input check_plaintext;

        begin

            // Reset
            rst_n = 0;
            start = 0;
            decrypt = 1;

            key = 128'h000102030405060708090A0B0C0D0E0F;
            nonce = 128'h101112131415161718191A1B1C1D1E1F;

            ad_in = ad_value;
            ad_present = ad_enable;
            ad_valid = 0;
            ad_last = 0;
            ad_bytes = 0;

            data_in = cipher_value;
            data_present = msg_enable;
            data_valid = 0;
            data_last = 0;
            data_bytes = 0;

            tag_in = supplied_tag;

            repeat(2) @(negedge clk);

            rst_n = 1;

            // Start decryption
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Associated data
            if (ad_enable) begin

                wait(dut.current_state == 5'd2);

                @(negedge clk);
                ad_valid = 1;
                ad_last = 1;
                ad_bytes = ad_length;

                @(negedge clk);
                ad_valid = 0;
                ad_last = 0;

            end

            // Message processing
            wait(dut.current_state == 5'd3);

            if (msg_enable) begin

                @(negedge clk);
                data_valid = 1;
                data_last = 1;
                data_bytes = msg_length;

                @(negedge clk);
                data_valid = 0;
                data_last = 0;

            end

            // Wait for completion
            wait(done == 1'b1);
            #1;

            // Display
            $display("\n");
            $display("================================================");
            $display("DECRYPTION TEST %0d: %0s",
                     test_number, test_name);
            $display("================================================");

            $display("AD Present          : %0d", ad_enable);
            $display("AD Bytes            : %0d", ad_length);
            $display("Ciphertext Present  : %0d", msg_enable);
            $display("Ciphertext Bytes    : %0d", msg_length);

            $display("------------------------------------------------");

            $display("Expected Plaintext  : %032h", expected_plain);
            $display("Actual Plaintext    : %032h", data_out);

            $display("------------------------------------------------");

            $display("Supplied Tag        : %032h", supplied_tag);
            $display("Expected Tag        : %032h", expected_tag);
            $display("Computed Tag        : %032h", tag);

            $display("------------------------------------------------");

            $display("Expected Auth       : %0d", expected_auth);
            $display("Actual Auth         : %0d", auth_valid);

            // Check results
            if (
                (auth_valid === expected_auth) &&

                (!check_plaintext ||
                 ((data_out & plain_mask) ===
                  (expected_plain & plain_mask))) &&

                (!check_computed_tag ||
                 (tag === expected_tag))
               ) begin

                $display("RESULT              : PASS");
                pass_count = pass_count + 1;

            end
            else begin

                $display("RESULT              : FAIL");
                fail_count = fail_count + 1;

            end

            $display("================================================");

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

        run_decrypt_test(
            1,
            "Empty AD + Empty Plaintext",

            128'h0, 5'd0, 1'b0,

            128'h0, 5'd0, 1'b0,

            128'h0,

            128'h4F9C278211BEC9316BF68F46EE8B2EC6,
            128'h4F9C278211BEC9316BF68F46EE8B2EC6,

            128'h0,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 2: 3-byte AD + Empty Plaintext
        // -------------------------------------------------

        run_decrypt_test(
            2,
            "3-byte AD + Empty Plaintext",

            128'h00000000000000000000000000323130,
            5'd3, 1'b1,

            128'h0, 5'd0, 1'b0,

            128'h0,

            128'hD127CF7D2CD4DA8930616C70B3619F42,
            128'hD127CF7D2CD4DA8930616C70B3619F42,

            128'h0,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 3: 16-byte AD + Empty Plaintext
        // -------------------------------------------------

        run_decrypt_test(
            3,
            "16-byte AD + Empty Plaintext",

            128'h3F3E3D3C3B3A39383736353433323130,
            5'd16, 1'b1,

            128'h0, 5'd0, 1'b0,

            128'h0,

            128'hE4230CDB8330EE9DC0CFD7C7B346E6DC,
            128'hE4230CDB8330EE9DC0CFD7C7B346E6DC,

            128'h0,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 4: Empty AD + 1-byte Ciphertext
        // -------------------------------------------------

        run_decrypt_test(
            4,
            "Empty AD + 1-byte Ciphertext",

            128'h0, 5'd0, 1'b0,

            128'h000000000000000000000000000000E8,
            5'd1, 1'b1,

            128'h00000000000000000000000000000020,

            128'hDD576ABA1CD3E6FC704DE02AEDB79588,
            128'hDD576ABA1CD3E6FC704DE02AEDB79588,

            128'h000000000000000000000000000000FF,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 5: Empty AD + 16-byte Ciphertext
        // -------------------------------------------------

        run_decrypt_test(
            5,
            "Empty AD + 16-byte Ciphertext",

            128'h0, 5'd0, 1'b0,

            128'hBBA297383172E8E3EAC56C24EEDEC3E8,
            5'd16, 1'b1,

            128'h2F2E2D2C2B2A29282726252423222120,

            128'h9EAA915C9DD3245D77048F24D46D27A7,
            128'h9EAA915C9DD3245D77048F24D46D27A7,

            128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 6: 3-byte AD + 1-byte Ciphertext
        // -------------------------------------------------

        run_decrypt_test(
            6,
            "3-byte AD + 1-byte Ciphertext",

            128'h00000000000000000000000000323130,
            5'd3, 1'b1,

            128'h00000000000000000000000000000066,
            5'd1, 1'b1,

            128'h00000000000000000000000000000020,

            128'h45B6BE39CDFAAB037BC4FE19676FF139,
            128'h45B6BE39CDFAAB037BC4FE19676FF139,

            128'h000000000000000000000000000000FF,

            1'b1, 1'b1, 1'b1
        );


        // -------------------------------------------------
        // TEST 7: Incorrect Authentication Tag
        // -------------------------------------------------

        run_decrypt_test(
            7,
            "Incorrect Authentication Tag",

            128'h0, 5'd0, 1'b0,

            128'h000000000000000000000000000000E8,
            5'd1, 1'b1,

            128'h00000000000000000000000000000020,

            128'hDD576ABA1CD3E6FC704DE02AEDB79588,

            128'hDD576ABA1CD3E6FC704DE02AEDB79589,

            128'h000000000000000000000000000000FF,

            1'b0, 1'b1, 1'b0
        );


        // -------------------------------------------------
        // TEST 8: Tampered Ciphertext
        // -------------------------------------------------

        run_decrypt_test(
            8,
            "Tampered Ciphertext",

            128'h0, 5'd0, 1'b0,

            128'h000000000000000000000000000000E9,
            5'd1, 1'b1,

            128'h0,

            128'h0,

            128'hDD576ABA1CD3E6FC704DE02AEDB79588,

            128'h0,

            1'b0, 1'b0, 1'b0
        );


        // -------------------------------------------------
        // FINAL SUMMARY
        // -------------------------------------------------

        $display("\n");
        $display("**********************************************");
        $display("       DECRYPTION AND AUTHENTICATION SUMMARY");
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


    // Simulation timeout
    initial begin

        #100000;

        $display("ERROR: Simulation timeout!");
        $finish;

    end

endmodule
