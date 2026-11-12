module serializer (
    input logic nRST,          // Active-low reset: 0 resets the module; 1 allows it to run
    input logic clk,           // Clock signal for the always_ff block at line 28
    input logic AUD_BCLK,      // Bit clock: each falling edge is a chance to output one bit
    input logic AUD_DACLRCK,   // Channel clock: this code treats 0 as left and 1 as right
    input logic [15:0] sample, // One 16-bit audio sample, copied into both channels
    output logic AUD_DACDAT    // Single output wire: carries the sample one bit at a time
);

// A 32-bit stereo frame has bit positions 31 through 0.
// Five bits are needed to store a number as large as 31.
logic [4:0] bit_index;

// Saves both channel samples while we send them.
// Bits [31:16] hold the left sample.
// Bits [15:0] hold the right sample.
// Saving a snapshot prevents changes to the input sample from
// changing the frame partway through transmission.
logic [31:0] sample_reg;

// Remembers LRCK's value from the previous falling edge of BCLK.
// Comparing this with the current LRCK lets us detect a channel change.
logic bl_clk_prev;

// Tracks whether there are still bits left to send:
// 1 = currently sending a frame; 0 = waiting for a new frame.
logic sending;

always_ff @(posedge clk or negedge nRST) begin
    if(!nRST) begin
        sending <= 1'b0;
        sample_reg <= 32'b0;
    end else if (AUD_DACLRCK == 1'b1 && bl_clk_prev == 1'b0 && AUD_BCLK == 1'b1) begin
        sending <= 1'b1;
        sample_reg <= {sample, sample};
    end

    if(bit_index == 0) begin
        sending <= 1'b0;
    end

    bl_clk_prev <= AUD_BCLK;
end

// Run this block on every falling edge of the bit clock,
// or immediately when nRST changes from 1 to 0.
always_ff @(negedge AUD_BCLK or negedge nRST) begin
    if (!nRST) begin
        // Put the output and all internal storage into known states.
        AUD_DACDAT <= 1'b0;
        bit_index <= 5'd31;
    end else begin

        // Save the current channel-clock value for the NEXT BCLK edge.
        // Because <= is a nonblocking assignment, the comparison below
        // still uses lrclk_prev's OLD value during this execution.

        // A new left channel begins when the previous LRCK was 1
        // and the current LRCK is 0.

        if (sending) begin
            // Put the selected bit onto the serial output wire.
            // The counter visits 31, 30, ... 16 for the left sample,
            // then 15, 14, ... 0 for the right sample.
            // A transition to right does not restart the counter.
            AUD_DACDAT <= sample_reg[bit_index];

            if (bit_index > 5'd0) begin
                // Move to the next bit for the next falling BCLK edge.
                bit_index <= bit_index - 5'd1;
            end
        end else begin
            // No frame is being sent. Hold the output low while waiting
            // for the next transition into the left channel.
            AUD_DACDAT <= 1'b0;
            bit_index <= 5'd31;
        end
    end
end

endmodule
