module sine_rom(
    input wire clk,
    input wire [13:0] addr, // 14-bit address for 16384 entries
    output reg signed [15:0] data_out  // 16-bit signed output
);
    // Memory array to hold the sine values
    reg signed [15:0] rom [0:16383]; // 16384 entries of 16-bit signed values

    initial begin
        // Load the ROM contents from the hex file
        $readmemh("sine_lut_16bit.hex", rom);
    end

    always_ff @(posedge clk) begin
        data_out <= rom[addr];
    end
endmodule
