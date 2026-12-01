module configure_codec(
  input logic nRST,
  input logic clk,
  inout wire I2C_SDA,
  output logic DONE,
  output logic I2C_SCL
);

logic start;
logic [6:0] ADDRESS;
logic [8:0] DATA;
logic BUSY;

typedef enum logic [2:0] {
  RESET,
  POWER_DOWN_CONTROL,
  ANALOG_PATH_CONTROL,
  DIGITAL_PATH_CONTROL,
  DAI_FORMAT,
  ACTIVE_CONTROL,
  CONTROL_DONE
} config_state_t;

config_state_t config_state = RESET; // Initial state

i2c i2c_instance (
  .nRST(nRST),
  .clk(clk),
  .start(start),
  .ADDRESS(ADDRESS),
  .DATA(DATA),
  .I2C_SDA(I2C_SDA),
  .I2C_SCL(I2C_SCL),
  .BUSY(BUSY)
);

assign DONE = config_state == CONTROL_DONE;
// See docs/Audio Chip Configuration.md for information on the configuration sequence and register values.
always_ff @(posedge clk or negedge nRST) begin
  if(!nRST) begin
    config_state <= RESET;
    start <= 1'b0;
    ADDRESS <= 7'b0000000;
    DATA <= 9'b000000000;
  end else if(!BUSY) begin
    casez(config_state)
      RESET: begin
        ADDRESS <= 7'b0001111;
        DATA <= 9'b000000000;
        start <= 1'b1;
        config_state <= POWER_DOWN_CONTROL;
      end
      POWER_DOWN_CONTROL: begin
        ADDRESS <= 7'b0000110;
        DATA <= 9'b000000111;
        start <= 1'b1;
        config_state <= ANALOG_PATH_CONTROL;
      end
      ANALOG_PATH_CONTROL: begin
        ADDRESS <= 7'b0000100;
        DATA <= 9'b000010010;
        start <= 1'b1;
        config_state <= DIGITAL_PATH_CONTROL;
      end
      DIGITAL_PATH_CONTROL: begin
        ADDRESS <= 7'b0000101;
        DATA <= 9'b000000000;
        start <= 1'b1;
        config_state <= DAI_FORMAT;
      end
      DAI_FORMAT: begin
        ADDRESS <= 7'b0000111;
        DATA <= 9'b001010011;
        start <= 1'b1;
        config_state <= ACTIVE_CONTROL;
      end 
      ACTIVE_CONTROL: begin
        ADDRESS <= 7'b0001001;
        DATA <= 9'b000000001;
        start <= 1'b1;
        config_state <= CONTROL_DONE;
      end
      CONTROL_DONE: ;
      default: config_state <= POWER_DOWN_CONTROL; // Reset to initial state
    endcase
  end else begin // Once it gets the start signal, its good
    start <= 1'b0;
  end

end

endmodule
