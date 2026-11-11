module serializer (
    input logic nRST, // Reset
    input logic AUD_BCLK, // Bit clock which says when to send the next bit
    input logic AUD_DACLRCK, // Left/Right channel clock
    input logic [15:0] sample, // 16-bit input
    output logic AUD_DACDAT // 1-bit long output wire
);

// Internal storage
logic [3:0] bit_index; // Current bit position
logic [15:0] sample_reg; // Current complete sample (sending the sample takes time and we don't want sample getting changed while sending over the bits so we save a "snapshot")
logic lrclk_prev; // Stores the previous value of AUD_DACLRCK
logic sending; // Rememberes if we're currently sending a sample or not (1 = sending, 0 = waiting)

// Run on each bit clock falling edge or whenever the reset goes low
always_ff @(negedge AUD_BCLK or negedge nRST) begin
    if (!nRST) begin
        // Initialize the output and internal storage
        AUD_DACDAT <= 1'b0; // Output goes to 0
        sample_reg <= 16'b0; // Current sample goes to 0
        bit_index <= 4'd15; // Bit index resets back to 15 (most significant bit)
        lrclk_prev <= 1'b0; // Previous value goes to 0
        sending <= 1'b0; // Wait for the channel boundary before sending
    end else begin
        // Save current LRCLK for the next clock edge (the comparison below still sees the previous value). This is so we can tell when the audio sample swithes between left an right audio channels.
        lrclk_prev <= AUD_DACLRCK;

        // If they aren't the same and the channel is left, make a screenshot of the new sample and set the bit index to max
        if (lrclk_prev != AUD_DACLRCK) begin
            if (AUD_DACLRCK == 1'b0) begin
                sample_reg <= sample;
            end
            bit_index <= 4'd15;
            sending <= 1'b1; // A sample is ready to send
        end else if (sending == 1'b1) begin
            AUD_DACDAT <= sample_reg[bit_index]; // Send the current bit

            // As long as the bit index isn't 0, make the current bit index reduce by one. If it is 0, make sending = 0 (stop sending)
            if (bit_index > 4'd0) begin
                bit_index <= bit_index - 4'd1;
            end else begin
                sending <= 1'b0;
            end
        end else begin
            AUD_DACDAT <= 1'b0; // Output zeros while waiting
        end
    end
end

endmodule
