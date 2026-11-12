module note_input #(
    parameter int DEBOUNCE_CYCLES = 245_760
)(
    input logic clk,
    input logic n_rst,
    input logic [3:0] key_n,
    output logic [31:0] ftw,
    output logic note_on
);

    logic [3:0] key_pressed;

    localparam  int  CW = $clog2(DEBOUNCE_CYCLES);
    localparam  logic [CW-1:0] LAST = CW'(DEBOUNCE_CYCLES - 1);

    logic [3:0] sync1, sync2;

    // Sync
    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            sync1 <= '0;
            sync2 <= '0;
        end else begin
            sync1 <= ~key_n;
            sync2 <= sync1;
        end
    end

    //Debounce
    logic [CW-1:0] count [0:3];

    always_ff @(posedge clk, negedge n_rst) begin
        if(!n_rst) begin
            key_pressed <= '0;
            for (int i = 0; i<4; i++) count[i] <= '0;
        end else begin
            for (int i=0; i<4; i++) begin
                if (sync2[i] == key_pressed[i])
                count[i] <= '0;
                else if (count[i] == LAST) begin
                    key_pressed[i] <= sync2[i];
                    count[i]  <= '0;
                end else
                    count[i] <= count[i] + 1'b1;
            end
        end
    end

    //Note select
    always_comb begin
        note_on = 1'b1;
        if      (key_pressed[0]) ftw = 32'd39_370_534; //440 Hz
        else if (key_pressed[1]) ftw = 32'd49_213_167; //550 Hz
        else if (key_pressed[2]) ftw = 32'd59_055_800; //660 Hz
        else if (key_pressed[3]) ftw = 32'd73_819_750; //825 Hz
        else begin
            ftw = '0;
            note_on = 1'b0;
        end
    end
endmodule
