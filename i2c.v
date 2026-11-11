module i2c(
  input logic nRST,
  input logic clk,
  input logic start,
  input logic [6:0] ADDRESS,
  input logic [8:0] DATA,
  inout logic I2C_SDA,
  output logic I2C_SCL,
  output logic BUSY
);

logic [8:0] data_reg;
logic [6:0] address_reg;
logic [7:0] codec_address = 8'b00110100;

typedef enum logic [0:2] {
  LOW_HIGH,
  HIGH,
  HIGH_LOW,
  LOW
} i2c_clk_state_t;

i2c_clk_state_t i2c_clk_state = LOW_HIGH; // Initial state of the I2C clock

typedef enum logic [0:2] {
  IDLE,
  START,
  WRITE,
  CHECK_ACK
} i2c_state_t;

i2c_state_t i2c_state = IDLE; // Initial state

logic [8:0] counter; 
logic [3:0] bit_counter;
logic [1:0] byte_counter;

logic wrote_this_cycle = 1'b0;

logic sda_out;
logic sda_oe;

assign I2C_SDA = sda_oe ? sda_out : 1'bz;

always_ff @(posedge clk or negedge nRST) begin
  if(!nRST) begin
    counter <= 9'b0;
    I2C_SCL <= 1'b1; // Idle state of I2C clock is high
    i2c_clk_state <= LOW_HIGH;
  end else if(i2c_state == IDLE) begin
    counter <= 9'b0;
    I2C_SCL <= 1'b1;
    i2c_clk_state <= LOW_HIGH;
  end else if(i2c_state != IDLE) begin
    if(counter == 9'd249) begin // 50 MHz / (2 * 100 kHz) - 1 = 249
      counter <= 9'b0;
      i2c_clk_state <= I2C_SCL ? HIGH_LOW : LOW_HIGH;
      I2C_SCL <= ~I2C_SCL; // Toggle the I2C clock
    end else begin
      if(counter == 9'd124) begin
        i2c_clk_state <= I2C_SCL ? HIGH : LOW;
      end
      counter <= counter + 1;
    end
  end else counter <= 9'b0;
end


always_comb begin
  BUSY = (i2c_state != IDLE);
end

always_ff @(posedge clk) begin  
  if (!nRST) begin
    i2c_state <= IDLE;
    data_reg <= 9'b0;
    address_reg <= 7'b0;
    bit_counter <= 4'b0;
    byte_counter <= 2'b0;
    sda_oe <= 1'b0;
    sda_out <= 1'b0;
    wrote_this_cycle <= 1'b0;
  end else begin
    case (i2c_state)
      IDLE: if (start) begin
        i2c_state <= START;
        data_reg <= DATA;
        address_reg <= ADDRESS;
      end
      START: begin
        if (i2c_clk_state == HIGH) begin
          sda_out <= 1'b0;
          sda_oe <= 1'b1;
          i2c_state <= WRITE;
        end
      end
      WRITE: begin
        if(i2c_clk_state == HIGH) begin
          wrote_this_cycle <= 1'b0;
        end
        if (i2c_clk_state == LOW && !wrote_this_cycle) begin
          if (bit_counter == 4'd8) begin
            bit_counter <= 4'b0;
            i2c_state <= CHECK_ACK;
          end else begin
            sda_oe <= 1'b1;
            if(byte_counter == 0) begin
              sda_out <= codec_address[7 - bit_counter]; // cause MSB first
            end else if (byte_counter == 1) begin
              sda_out <= bit_counter == 3'd7 ? data_reg[8] : address_reg[6 - bit_counter];
            end else begin
              sda_out <= data_reg[7 - bit_counter];
            end  

            bit_counter <= bit_counter + 1'b1;
            wrote_this_cycle <= 1'b1;   
          end
        end
      end
      CHECK_ACK: begin
        if(i2c_clk_state == LOW) begin
          sda_oe <= 1'b0;
        end
        if (i2c_clk_state == HIGH) begin
          if(!I2C_SDA) begin
            if (byte_counter == 2'd2) begin
              byte_counter <= 2'b0;
              sda_oe <= 1'b0;
              i2c_state <= IDLE;
            end else begin
              byte_counter <= byte_counter + 1;
              i2c_state <= WRITE;
            end
          end
        end
      end
      default: i2c_state <= IDLE;
    endcase
  end
end

endmodule
