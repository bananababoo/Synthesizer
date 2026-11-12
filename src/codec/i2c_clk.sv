module i2c_clock( // Outputs a 100 kHz clock for I2C communication
  input logic clk, // 50 MHz Clock Input
  input logic nRST, // Reset Signal
  output logic I2C_SCLK // I2C Clock
);

  logic [0:8] counter; 

  always_ff @(posedge clk or negedge nRST) begin
    if(!nRST) begin
      counter <= 9'b0;
      I2C_SCLK <= 1'b1; // Idle state of I2C clock is high
    end else begin
      if(counter == 9'd249) begin // 50 MHz / (2 * 100 kHz) - 1 = 249
        counter <= 9'b0;
        I2C_SCLK <= ~I2C_SCLK; // Toggle the I2C clock
      end else begin
        counter <= counter + 1;
      end
    end
  end

endmodule
