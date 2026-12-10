module tb_sdetector;
  // 1. Signals
  reg clk, reset, a, b;
  wire y;

  // 2. DUT instance
  sdetector dut(.clk(clk), .reset(reset), .a(a), .b(b), .y(y));

  // 3. Clock
  always #5 clk = ~clk;

  // 4. Stimulus
  initial begin
  clk = 0; reset = 1; a = 0; b = 0;
  @(posedge clk);   // wait for one rising edge
  reset = 0;        // release reset
  end

  initial begin
  $monitor("t=%0t state=%b a=%b b=%b y=%b", $time, dut.state, a, b, y);

  // Wait for reset to be released
  @(posedge clk);        
  wait(reset == 0);      
  @(negedge clk);        // settle on falling edge
  // state: S0

  // S0 → S0 (a=0)
  @(negedge clk); a = 0; b = 0;
  #1; // y must be 0
  if (y !== 1'b0) $error("FAIL: S0, a=0 — y=%b, expected 0", y);
  else            $display("PASS: S0, a=0");

  // S0 → S1 (a=1)
  @(negedge clk); a = 1; b = 0;
  #1; // y must be 0
  if (y !== 1'b0) $error("FAIL: S0, a=1 — y=%b, expected 0", y);
  else            $display("PASS: S0, a=1");


  // S1 → S3 (a=1, b=1)
  @(negedge clk); a = 1; b = 1;
  #1; // y must be b = 1
  if (y !== 1'b1) $error("FAIL: S1, a=1 b=1 — y=%b, expected 1", y);
  else            $display("PASS: S1, a=1 b=1");

  // S3 → S3 (a=1)
  @(negedge clk); a = 1; b = 0;
  #1; // y must be 1 (S3 always outputs 1)
  if (y !== 1'b1) $error("FAIL: S3, a=1 b=0 — y=%b, expected 1", y);
  else            $display("PASS: S3, a=1 b=0");

  // S3 → S2 (a=0)
  @(negedge clk); a = 0; b = 1;
  #1; // y must be 1 (still in S3)
  if (y !== 1'b1) $error("FAIL: S3, a=0 b=1 — y=%b, expected 1", y);
  else            $display("PASS: S3, a=0 b=1");

  // S2 → S0 (a=0)
  @(negedge clk); a = 0; b = 0;
  #1; // y must be b = 0
  if (y !== 1'b0) $error("FAIL: S2, a=0 b=0 — y=%b, expected 0", y);
  else            $display("PASS: S2, a=0 b=0");

  // S2 → S1 (a=1)
  // (need to go back to S2 first)
  @(negedge clk); a = 1; b = 0; // S0 → S1
  @(negedge clk); a = 0; b = 1; // S1 → S2, y = b = 1
  @(negedge clk); a = 1; b = 0; // S2 → S1, y = b = 0
  #1; y must be b = 0
  if (y !== 1'b0) $error("FAIL: S2, a=1 b=0 — y=%b, expected 0", y);
  else            $display("PASS: S2, a=1 b=0");

  // S1 → S2 (a=0)
  @(negedge clk); a = 0; b = 1; // S1 → S2, y = b = 1
  #1; // y must be b = 1
  if (y !== 1'b1) $error("FAIL: S1, a=0 b=1 — y=%b, expected 1", y);
  else            $display("PASS: S1, a=0 b=1");

  #20;
  $display("Simulation complete");
  $finish;
end
endmodule
