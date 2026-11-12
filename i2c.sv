module i2c(
  input logic nRST,
  input logic clk,
  input logic start,
  input logic [6:0] ADDRESS, // The codec register address
  input logic [8:0] DATA,    // The codec register data
  inout logic I2C_SDA,
  output logic I2C_SCL,
  output logic BUSY
);

  // This file implements the specification found on page 43 of https://cdn.sparkfun.com/datasheets/Dev/Arduino/Shields/WolfsonWM8731.pdf
  // Generally, writes are made on the middle of the low clock, and reads are made on the middle of the high clock

  logic [8:0] data_reg;
  logic [6:0] address_reg;
  logic [7:0] codec_address = 8'b00110100; // The codec device address, this will never change

  typedef enum logic [2:0] {
    IDLE,
    START,     // Pull Down SDA while SCL High
    WRITE,     // Write 8 bits on SDA while SCL Low
    CHECK_ACK, // Check the acknowledgment bit while SCL High
    STOP       // Pull Up SDA while SCL High
  } i2c_state_t;

  i2c_state_t i2c_state = IDLE; // Initial state

  logic [8:0] counter = 0;      // Clock cycle counter
  logic [3:0] bit_counter = 0;  // Bit counter
  logic [1:0] byte_counter = 0; // Byte counter

  logic sda_out; // SDA output value (0 = pull low, 1 = release to high-Z)

  logic I2C_LOW;
  logic I2C_HIGH;
  logic I2C_FALLING;

  assign I2C_SDA = sda_out ? 1'bz : 1'b0;

  assign I2C_LOW     = (counter == 9'd124) && !I2C_SCL; // 124 because it is 1/2th of 249, the middle of the clock
  assign I2C_HIGH    = (counter == 9'd124) && I2C_SCL; 
  assign I2C_FALLING = (counter == 9'd249) && I2C_SCL; // 249 because it is the end of the clock cycle

  assign BUSY = (i2c_state != IDLE) || start;


  // I2C clock generation and counter logic
  always_ff @(posedge clk or negedge nRST) begin
    if (!nRST) begin
      counter <= 9'b0;
      I2C_SCL <= 1'b1; // Idle state of I2C clock is high
    end else if (i2c_state == IDLE) begin
      counter <= 9'b0;
      I2C_SCL <= 1'b1;
    end else begin
      if (counter == 9'd249) begin // 50 MHz / (2 * 100 kHz) - 1 = 249
        counter <= 9'b0;
        I2C_SCL <= ~I2C_SCL; // Toggle the I2C clock
      end else begin
        counter <= counter + 1;
      end
    end
  end

  // I2C state machine logic
  always_ff @(posedge clk or negedge nRST) begin
    if (!nRST) begin
      i2c_state    <= IDLE;
      data_reg     <= 9'b0;
      address_reg  <= 7'b0;
      bit_counter  <= 4'b0;
      byte_counter <= 2'b0;
      sda_out      <= 1'b1;
    end else begin
      case (i2c_state)
        IDLE: begin
          if (start) begin
            i2c_state   <= START;
            data_reg    <= DATA;
            address_reg <= ADDRESS;
          end
        end

        START: begin
          if (I2C_HIGH) begin // Pull down SDA while SCL is high
            sda_out   <= 1'b0;
            i2c_state <= WRITE;
          end
        end

        WRITE: begin
          if (I2C_FALLING && bit_counter == 4'd8) begin // Check for acknowledgment, we are past the 8th bit
            bit_counter <= 4'b0;
            sda_out     <= 1'b1;
            i2c_state   <= CHECK_ACK;
          end
          if (I2C_LOW) begin
            if (byte_counter == 0) begin // Write codec address
              sda_out <= codec_address[7 - bit_counter]; // MSB first
            end else if (byte_counter == 1) begin // Write register address
              sda_out <= (bit_counter == 4'd7) ? data_reg[8] : address_reg[6 - bit_counter];
            end else begin // Write data
              sda_out <= data_reg[7 - bit_counter];
            end
            bit_counter <= bit_counter + 1'b1;
          end
        end

        CHECK_ACK: begin
          if (I2C_HIGH) begin // Check acknowledgment while SCL is high
            if (!I2C_SDA) begin // If acknowledgment received
              if (byte_counter == 2'd2) begin
                byte_counter <= 2'b0;
                sda_out      <= 1'b1;
                i2c_state    <= STOP;
              end else begin
                byte_counter <= byte_counter + 1;
                i2c_state    <= WRITE;
              end
            end else begin // If no acknowledgment received
              byte_counter <= 2'b0;
              bit_counter  <= 4'b0;
              $display("ERROR: NO ACK");
              i2c_state    <= STOP;
            end
          end
        end

        STOP: begin
          if (I2C_LOW) begin
            sda_out <= 1'b0;
          end else if (I2C_HIGH) begin
            sda_out   <= 1'b1;
            i2c_state <= IDLE;
          end
        end

        default: i2c_state <= IDLE;
      endcase
    end
  end

endmodule
