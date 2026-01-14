`timescale 1ns / 1ps

module tb_sign_detection_top;
    parameter integer n = 16;

    localparam [63:0] M1     = (64'd1 << (n + 1)) - 64'd1;
    localparam [63:0] M2     = (64'd1 << n) - 64'd1;
    localparam [63:0] M3     = (64'd1 << n);
    localparam [63:0] M      = M1 * M2 * M3;
    localparam [63:0] M_HALF = M / 64'd2;

    reg  [n:0]   x1_tb;
    reg  [n-1:0] x2_tb;
    reg  [n-1:0] x3_tb;
    wire         sign_bit_out;

    integer test_count = 0;
    integer fail_count = 0;

    integer file_handle;
    integer scan_code;
    reg [1023:0] testcase_path;
    reg signed [63:0] dec_val;
    integer expected_sign;

    sign_detection_top #(.n(n)) dut (
        .x1(x1_tb),
        .x2(x2_tb),
        .x3(x3_tb),
        .sign_bit(sign_bit_out)
    );

    task check_value(input signed [63:0] signed_val, input exp_sign);
        reg [63:0] rns_val;
        begin
            rns_val = (signed_val < 0) ? (M + signed_val) : signed_val;
            x1_tb   = rns_val % M1;
            x2_tb   = rns_val % M2;
            x3_tb   = rns_val % M3;
            #1;

            test_count = test_count + 1;
            if (sign_bit_out !== exp_sign) begin
                $display("FAIL: val=%0d -> got %b, exp %b", signed_val, sign_bit_out, exp_sign);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $display("=== Running tb_sign_detection_top (n=%0d) ===", n);

        // Edge cases
        check_value(-$signed(M_HALF), 1'b1);
        check_value(-$signed(M_HALF) + 64'sd1, 1'b1);
        check_value(-64'sd1, 1'b1);
        check_value(64'sd0, 1'b0);
        check_value(64'sd1, 1'b0);
        check_value($signed(M_HALF) - 64'sd1, 1'b0);

        // CSV test vectors
        if (!$value$plusargs("TESTCASE=%s", testcase_path)) begin
            testcase_path = "tb/testcase.csv";
        end
        file_handle = $fopen(testcase_path, "r");
        if (file_handle == 0) begin
            file_handle = $fopen("testcase.csv", "r");
        end

        if (file_handle == 0) begin
            $display("FAIL: Could not open testcase.csv");
            fail_count = fail_count + 1;
        end else begin
            while (!$feof(file_handle)) begin
                scan_code = $fscanf(file_handle, "%d,%d\n", dec_val, expected_sign);
                if (scan_code == 2) begin
                    check_value(dec_val, expected_sign[0]);
                end
            end
            $fclose(file_handle);
        end

        if (fail_count == 0) begin
            $display("PASS: %0d/%0d vectors passed.", test_count, test_count);
        end else begin
            $display("FAIL: %0d/%0d vectors failed.", fail_count, test_count);
        end
        $finish;
    end
endmodule
