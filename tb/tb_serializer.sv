`timescale 1ns/1ps
`include "synthesizer_pkg.sv"


module tb_serializer;

    logic nRST;
    logic clk;
    logic AUD_BCLK;
    logic AUD_DACLRCK;
    logic [15:0] sample;
    logic AUD_DACDAT;

    serializer dut (
        .nRST(nRST),
        .clk(clk),
        .AUD_BCLK(AUD_BCLK),
        .AUD_DACLRCK(AUD_DACLRCK),
        .sample(sample),
        .AUD_DACDAT(AUD_DACDAT)
    );

    // Initialize both clocks.
    initial begin
        clk = 1'b0;
        AUD_BCLK = 1'b0;
    end

    // Master clock: one full cycle every 1 ns.
    always #0.5 clk = ~clk;

    // Bit clock: one full cycle every 20 ns.
    // There are 20 master-clock cycles per bit-clock cycle.
    always #10 AUD_BCLK = ~AUD_BCLK;

    initial begin
        $timeformat(-9, 0, " ns", 0);

        // Start in reset with the frame-start pulse low.
        nRST = 1'b0;
        AUD_DACLRCK = 1'b0;
        sample = 16'b1010_0101_1100_0011;

        #25;
        nRST = 1'b1;

        // FIRST FRAME
        // Raise LRCK shortly after a falling BCLK edge.
        // The 1 ns delay avoids changing it at the same instant
        // that the serializer's falling-edge block runs.
        @(negedge AUD_BCLK);
        #1;
        AUD_DACLRCK = 1'b1;

        // Lower LRCK one full BCLK cycle later.
        // This is a frame-start pulse, not a left/right selector.
        @(negedge AUD_BCLK);
        #1;
        AUD_DACLRCK = 1'b0;

        // Change the input while the saved frame is being sent.
        // This should NOT change the frame already captured.
        repeat (8) @(negedge AUD_BCLK);
        #1;
        sample = 16'b0;

        // Leave enough time for transmission to finish.
        repeat (32) @(negedge AUD_BCLK);

        // SECOND FRAME
        // Set the new sample before generating its start pulse.
        #1;
        sample = 16'b1100_0011_1010_0101;

        @(negedge AUD_BCLK);
        #1;
        AUD_DACLRCK = 1'b1;

        // Again, keep LRCK high for only one BCLK cycle.
        @(negedge AUD_BCLK);
        #1;
        AUD_DACLRCK = 1'b0;

        // Test that this frame also keeps its saved sample.
        repeat (8) @(negedge AUD_BCLK);
        #1;
        sample = 16'b0;

        repeat (32) @(negedge AUD_BCLK);
        #1;
        $finish;
    end

    // Save signals for waveform viewing.
    initial begin
        $dumpfile("serializer.vcd");
        $dumpvars(0, tb_serializer);
    end

    // Display the data at each rising BCLK edge.
    // The serializer changes DATA on falling edges,
    // so DATA should be stable when printed here.
    always @(posedge AUD_BCLK) begin
        if (nRST) begin
            $display(
                "time=%0t LRCLK=%b DATA=%b",
                $time, AUD_DACLRCK, AUD_DACDAT
            );
        end
    end

endmodule
