`timescale 1ns/1ps

module tb_voice_bank;

  // ---------------- Parameters ----------------
  localparam int N     = 4;
  localparam int SHIFT = $clog2(N);

  // Must match the integer CALCULATE_PHASE_INCREMENT macro
  localparam logic [31:0] FTW_440 = 32'd39370534;
  localparam logic [31:0] FTW_550 = 32'd49213167;
  localparam logic [31:0] FTW_660 = 32'd59055800;
  localparam logic [31:0] FTW_825 = 32'd73819750;
  localparam logic [31:0] LFO_INC = 32'd626349;     // 7 Hz

  // ---------------- DUT signals ----------------
  logic               xck  = 1'b0;
  logic               nRST = 1'b0;
  logic               sample_clk;
  logic               lfo_en  = 1'b0;
  logic [N-1:0]       note_en = '0;
  logic [N-1:0][31:0] ftw;
  logic signed [15:0] pcm_sample;

  assign ftw = {FTW_825, FTW_660, FTW_550, FTW_440};   // ftw[0] = 440 Hz

  voice_bank #(.NUM_VOICES(N)) dut (
    .xck        (xck),
    .nRST       (nRST),
    .sample_clk (sample_clk),
    .lfo_en     (lfo_en),
    .note_en    (note_en),
    .ftw        (ftw),
    .pcm_sample (pcm_sample)
  );

  // ---------------- Clocks ----------------
  always #40.69 xck = ~xck;                  // ~12.288 MHz

  // LRCLK = xck / 256 (like the codec). Held low in reset so the
  // first rising edge is clean.
  logic [7:0] div;
  always @(posedge xck or negedge nRST) begin
    if (!nRST) begin
      div        <= '0;
      sample_clk <= 1'b0;
    end else begin
      div        <= div + 8'd1;
      sample_clk <= div[7];
    end
  end

  // ---------------- Golden model ----------------
  logic signed [15:0] rom_m [0:16383];
  initial $readmemh("sine_lut_16bit.hex", rom_m);

  logic [31:0]        m_phase [N];
  logic [31:0]        m_lfo_phase  = '0;
  logic signed [15:0] m_lfo_sample = '0;

  initial for (int v = 0; v < N; v++) m_phase[v] = '0;

  // Mirrors low_frequency_osc. If you change the vibrato depth, change this too.
  function automatic logic [15:0] m_ratio(input logic signed [15:0] s);
    logic signed [15:0] off;
    off = $signed(s[15:3]) >>> 3;
    return 16'h8000 + off;
  endfunction

  // Runs one frame of the model and returns the expected pcm_sample
  function automatic int model_frame(input logic [N-1:0] en, input logic lfo);
    logic [15:0] ratio;
    logic [47:0] prod;
    int          sum = 0;

    ratio = lfo ? m_ratio(m_lfo_sample) : 16'h8000;   // uses LAST frame's LFO sample

    for (int v = 0; v < N; v++) begin
      prod       = 48'(ftw[v]) * 48'(ratio);
      m_phase[v] = m_phase[v] + prod[46:15];          // step, then output
      if (en[v]) sum += rom_m[m_phase[v][31:18]];
    end

    m_lfo_sample = rom_m[m_lfo_phase[31:18]];         // output, then step
    m_lfo_phase  = m_lfo_phase + LFO_INC;

    return sum >>> SHIFT;
  endfunction

  // ---------------- Checker (once per LRCLK) ----------------
  logic signed [15:0] expected = '0;
  logic signed [15:0] prev     = '0;
  bit                 have_exp = 0;
  int                 frames = 0, errors = 0, crossings = 0;
  int                 fd;

  always @(posedge sample_clk) begin
    // The previous frame finished ~250 xck cycles ago, so pcm_sample is final
    if (have_exp) begin
      if (pcm_sample !== expected) begin
        errors++;
        if (errors <= 10)
          $display("[%0t] MISMATCH frame %0d: expected %0d, got %0d (note_en=%b lfo_en=%b)",
                   $time, frames - 1, expected, pcm_sample, note_en, lfo_en);
      end
      if (prev < 0 && pcm_sample >= 0) crossings++;
      prev = pcm_sample;
      $fdisplay(fd, "%0d", pcm_sample);
    end
    expected = 16'(model_frame(note_en, lfo_en));
    have_exp = 1;
    frames++;
  end

  // Frame overrun check: a new tick must never arrive mid-frame
  always @(posedge xck)
    if (nRST && dut.sample_clk_posedge && !dut.done) begin
      errors++;
      $display("[%0t] OVERRUN: new LRCLK tick before frame finished", $time);
    end

  // ---------------- Test sequence ----------------
  task automatic run_test(input string name, input logic [N-1:0] en,
                          input logic lfo, input int n_frames, input int exp_cross);
    int e0;
    @(negedge sample_clk);            // change inputs between frames
    note_en   = en;
    lfo_en    = lfo;
    e0        = errors;
    crossings = 0;
    repeat (n_frames) @(posedge sample_clk);
    $display("%-26s frames=%0d mismatches=%0d crossings=%0d",
             name, n_frames, errors - e0, crossings);
    if (exp_cross >= 0 && (crossings < exp_cross - 1 || crossings > exp_cross + 1)) begin
      errors++;
      $display("  PITCH FAIL: expected ~%0d crossings", exp_cross);
    end
  endtask

  initial begin
    fd = $fopen("pcm_out.txt", "w");

    #1;
    if ($isunknown(rom_m[4096]) || rom_m[4096] == 16'sd0)
      $fatal(1, "sine_lut_16bit.hex not loaded. Run the sim from the folder that contains it.");

    repeat (5) @(posedge xck);
    @(negedge xck) nRST = 1'b1;

    //        name                     note_en  lfo  frames  crossings
    run_test("440 Hz alone",           4'b0001, 0,   4800,   44);
    run_test("550 Hz alone",           4'b0010, 0,   4800,   55);
    run_test("660 Hz alone",           4'b0100, 0,   4800,   66);
    run_test("825 Hz alone",           4'b1000, 0,   4800,   82);
    run_test("chord, LFO off",         4'b1111, 0,   4800,   -1);
    run_test("chord, LFO on",          4'b1111, 1,   9600,   -1);
    run_test("release (silence)",      4'b0000, 0,   480,    -1);

    $fclose(fd);
    if (errors == 0) $display("\n*** PASS ***");
    else             $display("\n*** FAIL: %0d errors ***", errors);
    $finish;
  end

  // Optional waveform: first 20 frames only (+trace on the command line)
  initial if ($test$plusargs("trace")) begin
    $dumpfile("voice_bank.fst");
    $dumpvars(0, tb_voice_bank);
    repeat (20) @(posedge sample_clk);
    $dumpoff;
  end

endmodule
