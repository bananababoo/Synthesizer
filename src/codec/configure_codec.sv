module configure_codec(
  input logic I2C_CL,
  output logic DONE
);

typedef enum logic [0:2] {
  POWER_DOWN_CONTROL, // Register: 0000110 Data: 1110000
  ANALOG_PATH_CONTROL, // Register: 0000100 Data: 01001000
  DIGITAL_PATH_CONTROL, // Register: 0000101 Data: 00000000
  DAI_FORMAT, // Register: 0000111 Data: 01000010
  ACTIVE_CONTROL // Register: 0001001 Data: 00000001

} config_state_t;

config_state_t config_state = POWER_DOWN_CONTROL; // Initial state
logic [2:0] counter = 4'd0; // Counter to track bit amount

always_ff @(posedge I2C_CL) begin
  DONE = 1'b0; 
  // Waiting on I2C module
  casez (config_state)
    POWER_DOWN_CONTROL: counter <= 4'd0; // POWER_DOWN_CONTROL
    ANALOG_PATH_CONTROL: counter <= 4'd0; // ANALOG_PATH_CONTROL
    DIGITAL_PATH_CONTROL: counter <= 4'd0; // DIGITAL_PATH_CONTROL
    DAI_FORMAT: counter <= 4'd0; // DAI_FORMAT
    ACTIVE_CONTROL: counter <= 4'd0; // ACTIVE_CONTROL
    default: counter <= 4'd0; // Reset to initial state
  endcase
end

endmodule
