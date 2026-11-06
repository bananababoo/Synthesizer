`timescale 1ns/1ps

module tb_serializer;

    logic nRST;
    logic AUD_BCLK;
    logic AUD_DACLRCK;
    logic [15:0] sample;
    logic AUD_DACDAT;

    serializer dut (
        .nRST(nRST),
        .AUD_BCLK(AUD_BCLK),
        .AUD_DACLRCK(AUD_DACLRCK),
        .sample(sample),
        .AUD_DACDAT(AUD_DACDAT)
    );

    initial begin
        AUD_BCLK = 1'b0;
    end

    always #10 AUD_BCLK = ~AUD_BCLK;

    initial begin
        $timeformat(-9, 0, " ns", 0);

        nRST = 1'b0;
        AUD_DACLRCK = 1'b0;
        sample = 16'b1010_0101_1100_0011;

        #25;
        nRST = 1'b1;

        #20;
        AUD_DACLRCK = 1'b1; // Change channel at 45 ns

        #160;
        sample = 16'b0;

        #240;
        sample = 16'b1100_0011_1010_0101;
        AUD_DACLRCK = 1'b0;

        #160;
        sample = 16'b0;

        #240;
        AUD_DACLRCK = 1'b1; // 845 ns

        #400;
        $finish;
    end

    initial begin
        $dumpfile("serializer.vcd");
        $dumpvars(0, tb_serializer);
    end

    always @(posedge AUD_BCLK) begin
        if (nRST)
            $display("time=%0t LRCLK=%b DATA=%b", $time, AUD_DACLRCK, AUD_DACDAT);
    end

endmodule