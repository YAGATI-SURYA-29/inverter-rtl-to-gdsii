`timescale 1ns/1ps

module tb_inverter;
    reg  in;
    wire out;
    integer pass_count;
    integer fail_count;

    inverter dut (
        .in  (in),
        .out (out)
    );

    initial begin
        $dumpfile("inverter.vcd");
        $dumpvars(0, tb_inverter);

        pass_count = 0;
        fail_count = 0;

        in = 1'b0;
        #10;
        if (out === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] in=0 -> out=%0b", out);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] in=0 -> got out=%0b, expected 1", out);
        end

        in = 1'b1;
        #10;
        if (out === 1'b0) begin
            pass_count = pass_count + 1;
            $display("[PASS] in=1 -> out=%0b", out);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] in=1 -> got out=%0b, expected 0", out);
        end

        $display("---------------------------------------------------------");
        $display("TEST SUMMARY: %0d passed, %0d failed", pass_count, fail_count);
        $display("---------------------------------------------------------");

        if (fail_count != 0)
            $fatal(1, "Inverter testbench failed.");

        $finish;
    end
endmodule
