module serializer (
    input logic nRST,          // Active-low reset: 0 resets; 1 runs
    input logic clk,           // Master clock: runs faster than BCLK
    input logic AUD_BCLK,      // Bit clock: output changes on falling edges
    input logic AUD_DACLRCK,   // One-BCLK pulse that starts a stereo frame
    input logic signed [15:0] sample, // One sample, copied into both channels
    output logic AUD_DACDAT    // Serial audio output: one bit at a time
);

// Counts down from 31 to 0 for the 32-bit stereo frame.
logic [4:0] bit_index;

// Snapshot of both channels:
// [31:16] = left sample; [15:0] = right sample.
// Changes to the input sample do not alter this saved frame.
logic [31:0] sample_reg;

// Previous BCLK value, sampled by the master clock.
// Used to detect a rising edge of BCLK.
logic bl_clk_prev;

// High while a frame is being transmitted.
logic sending;

// Goes high only AFTER the final bit is placed on the output.
logic frame_done;


// Capture the sample and control whether transmission is active.
always_ff @(posedge clk or negedge nRST) begin
    if (!nRST) begin
        sending <= 1'b0;
        sample_reg <= 32'b0;
        bl_clk_prev <= 1'b0;
    end else begin
        // Save BCLK for comparison on the next master-clock edge.
        // The condition below uses bl_clk_prev's OLD value.
        bl_clk_prev <= AUD_BCLK;

        // The final bit has already been sent.
        if (frame_done) begin
            sending <= 1'b0;

        // Detect a rising BCLK edge while the frame-start pulse
        // is high. LRCK must be high for only one BCLK cycle.
        end else if (AUD_DACLRCK == 1'b1 && bl_clk_prev == 1'b0 && AUD_BCLK == 1'b1) begin
            sending <= 1'b1;

            // Save identical samples for left and right.
            sample_reg <= {sample, sample};
        end
    end
end


// Output one saved bit on each falling BCLK edge.
always_ff @(negedge AUD_BCLK or negedge nRST) begin
    if (!nRST) begin
        AUD_DACDAT <= 1'b0;
        bit_index <= 5'd31;
        frame_done <= 1'b0;
    end else begin
        if (sending) begin
            // Send bits 31 through 16 for the left channel,
            // followed by bits 15 through 0 for the right channel.
            AUD_DACDAT <= sample_reg[bit_index];

            if (bit_index == 5'd0) begin
                // Bit 0 is being placed on the output NOW.
                // Tell the master-clock block we have finished.
                frame_done <= 1'b1;
            end else begin
                // Select the next bit for the next falling edge.
                bit_index <= bit_index - 5'd1;
            end
        end else begin
            // No frame is active. Prepare for the next one.
            AUD_DACDAT <= 1'b0;
            bit_index <= 5'd31;
            frame_done <= 1'b0;
        end
    end
end

endmodule
