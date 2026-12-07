// Shared helpers for board unit testbenches. The includer declares clk.
int errors = 0;
task automatic check(input bit cond, input string msg);
    if (!cond) begin
        errors++;
        $display("[FAIL] %0t %s", $time, msg);
    end
endtask
task automatic finish_test(input string name);
    if (errors == 0) $display("PASS %s", name);
    else $display("FAIL %s: %0d errors", name, errors);
    if (errors != 0) $fatal(1, "%s failed", name);
    $finish;
endtask
