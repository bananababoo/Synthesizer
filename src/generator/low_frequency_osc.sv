module low_frequency_osc (
    input logic signed[15:0] lfo_sample,
    output logic [15:0] ratio
);

  logic signed [15:0] offset_q1_15;
  logic unsigned [15:0] ratio_q1_15;
 
  // this implecitly right-shifts with leading 1s or 0s depending on positive or negative
  assign offset_q1_15 = $signed(lfo_sample[15:3]) >>> 3; // Convert rom_data to signed Q1.15 format [-1, 1], to range [-0.125, 0.12497...], represented as -16'sd4096 to +16'sd4095 (sd is signed decimal)
  assign ratio_q1_15 = 16'(unsigned'($signed(17'h08000) + 17'(offset_q1_15))); // Add 1.0 to conver to unsigned Q1.15 format [0, 2] to the offset, to range [0.875, 1.125] represented as (16'h7000 to 16'h8FFF)

  assign ratio = ratio_q1_15;
    
endmodule
