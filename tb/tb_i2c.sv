`timescale 1ns / 1ps

module tb_i2c ();

  // -------------------------------------------------------------------------
  // Parameters & Signals
  // -------------------------------------------------------------------------
  localparam CLK_PERIOD = 20; // 50 MHz clock (20 ns period)
  localparam [7:0] WM8731_ADDR = 8'b00110100; // 0x34 (7-bit 0x1A + Write bit 0)

  logic       nRST;
  logic       clk;
  logic       start;
  logic [6:0] ADDRESS;
  logic [8:0] DATA;
  tri1        I2C_SDA;
  logic       I2C_SCL;
  logic       BUSY;

  // Slave model internal signals
  logic       slave_sda_drv;
  logic [7:0] rx_byte [0:2];
  int         test_num = 0;
  int         errors   = 0;

  // open-drain bus pull-up resolution:
  // Low if either the Slave (ACK) or Master (dut) pulls low; otherwise pulled High (1'b1)
  assign I2C_SDA = slave_sda_drv ? 1'b0 : 1'bz;

  // -------------------------------------------------------------------------
  // DUT Instantiation
  // -------------------------------------------------------------------------
  i2c dut (
    .nRST    (nRST),
    .clk     (clk),
    .start   (start),
    .ADDRESS (ADDRESS),
    .DATA    (DATA),
    .I2C_SDA (I2C_SDA),
    .I2C_SCL (I2C_SCL),
    .BUSY    (BUSY)
  );

  // -------------------------------------------------------------------------
  // 50 MHz System Clock Generation
  // -------------------------------------------------------------------------
  initial begin
    clk = 1'b0;
    forever #(CLK_PERIOD / 2) clk = ~clk;
  end

  // -------------------------------------------------------------------------
  // Waveform Dumping for Surfer
  // -------------------------------------------------------------------------
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_i2c);
  end

  // -------------------------------------------------------------------------
  // Behavioral WM8731 2-Wire Slave Task
  // -------------------------------------------------------------------------
  task automatic wm8731_slave_listen(
    output logic [7:0] cap_dev_addr,
    output logic [6:0] cap_reg_addr,
    output logic [8:0] cap_reg_data
  );
    slave_sda_drv = 1'b0;

    // 1. Wait for START condition (SDA falling edge while SCL is high)
    @(negedge I2C_SDA iff (I2C_SCL === 1'b1));
    $display("[%0t ns] [SLAVE] START condition detected.", $time);

    // 2. Receive 3 bytes (8 data bits + 1 ACK bit per byte)
    for (int b = 0; b < 3; b++) begin
      // Sample 8 bits MSB-first on each rising edge of I2C_SCL
      for (int i = 7; i >= 0; i--) begin
        @(posedge I2C_SCL);
        rx_byte[b][i] = I2C_SDA;
      end

      // Wait for 8th falling edge of I2C_SCL (where I2C_FALLING releases sda_oe)
      @(negedge I2C_SCL);
      #(CLK_PERIOD * 15);   // Wait 300 ns, then pull SDA low for ACK
      slave_sda_drv = 1'b1;

      // Hold ACK through the 9th clock pulse
      @(posedge I2C_SCL);
      @(negedge I2C_SCL);
      #(CLK_PERIOD * 5);
      slave_sda_drv = 1'b0; // Release SDA
    end

    // 3. Wait for STOP condition (SDA rising edge while SCL is high)
    @(posedge I2C_SDA iff (I2C_SCL === 1'b1));
    $display("[%0t ns] [SLAVE] STOP condition detected.", $time);

    // Unpack WM8731 24-bit frame
    cap_dev_addr = rx_byte[0];
    cap_reg_addr = rx_byte[1][7:1];
    cap_reg_data = {rx_byte[1][0], rx_byte[2]};
  endtask

  // -------------------------------------------------------------------------
  // Master Transaction & Self-Check Task
  // -------------------------------------------------------------------------
  task automatic send_and_verify(
    input string      reg_name,
    input logic [6:0] exp_addr,
    input logic [8:0] exp_data
  );
    logic [7:0] got_dev_addr;
    logic [6:0] got_reg_addr;
    logic [8:0] got_reg_data;

    test_num++;
    $display("\n==========================================================");
    $display("Test %0d: %s | Reg Addr = 7'b%07b (0x%02h) | Data = 9'b%09b (9'h%03h)", 
             test_num, reg_name, exp_addr, exp_addr, exp_data, exp_data);
    $display("==========================================================");

    fork
      begin
        @(posedge clk);
        ADDRESS <= exp_addr;
        DATA    <= exp_data;
        start   <= 1'b1;
        @(posedge clk);
        start   <= 1'b0;
        @(negedge BUSY);
      end
      begin
        wm8731_slave_listen(got_dev_addr, got_reg_addr, got_reg_data);
      end
    join

    if (got_dev_addr !== WM8731_ADDR) begin
      $error("[FAIL] Device Addr mismatch! Expected: 0x%02h, Got: 0x%02h", WM8731_ADDR, got_dev_addr);
      errors++;
    end
    if (got_reg_addr !== exp_addr) begin
      $error("[FAIL] Reg Addr mismatch! Expected: 7'b%07b, Got: 7'b%07b", exp_addr, got_reg_addr);
      errors++;
    end
    if (got_reg_data !== exp_data) begin
      $error("[FAIL] Reg Data mismatch! Expected: 9'b%09b, Got: 9'b%09b", exp_data, got_reg_data);
      errors++;
    end

    if ((got_dev_addr === WM8731_ADDR) && (got_reg_addr === exp_addr) && (got_reg_data === exp_data)) begin
      $display("[PASS] Verified -> DevAddr: 0x%02h | RegAddr: 7'b%07b | Data: 9'b%09b",
               got_dev_addr, got_reg_addr, got_reg_data);
    end

    #(CLK_PERIOD * 500);
  endtask

  // -------------------------------------------------------------------------
  // Main Stimulus Sequence (Exact Board WM8731 Initialization Sequence)
  // -------------------------------------------------------------------------
  initial begin
    nRST          = 1'b1;
    start         = 1'b0;
    ADDRESS       = 7'b0000000;
    DATA          = 9'b000000000;
    slave_sda_drv = 1'b0;

    // Reset sequence
    #(CLK_PERIOD * 2);
    nRST = 1'b0;
    #(CLK_PERIOD * 10);
    nRST = 1'b1;
    #(CLK_PERIOD * 10);

    // 1. Reset Register (0001111) -> Reset all registers to default
    send_and_verify("Reset Register (R15)", 
                    7'b0001111, 9'b000000000);

    // 2. Power Down Control (0000110) -> DACPD=0, OUTPD=0, POWEROFF=0
    send_and_verify("Power Down Control (R6)", 
                    7'b0000110, 9'b000000111);

    // 3. Analog Audio Path Control (0000100) -> DACSEL=1, BYPASS=0
    send_and_verify("Analog Audio Path Control (R4)", 
                    7'b0000100, 9'b000010010);

    // 4. Digital Audio Path Control (0000101) -> DACMU=0 (Unmute)
    send_and_verify("Digital Audio Path Control (R5)", 
                    7'b0000101, 9'b000000000);

    // 5. Digital Audio Interface Format (0000111) -> MS=1 (Master), IWL=00 (16-bit), FORMAT=11 (DSP Mode)
    send_and_verify("Digital Audio Interface Format (R7)", 
                    7'b0000111, 9'b001010011);

    // 6. Active Control (0001001) -> ACTIVE=1
    send_and_verify("Active Control (R9)", 
                    7'b0001001, 9'b000000001);

    $display("\n==========================================================");
    if (errors == 0)
      $display("ALL %0d WM8731 INIT TESTS PASSED SUCCESSFULLY!", test_num);
    else
      $display("SIMULATION FAILED WITH %0d ERRORS.", errors);
    $display("==========================================================\n");

    $finish;
  end

  // Timeout watchdog (8 ms for 6 transactions)
  initial begin
    #(8_000_000);
    $display("[TIMEOUT] Simulation hung!");
    $finish;
  end

endmodule
