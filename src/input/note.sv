 `include "synthesizer_pkg.sv"

module note_input #(
    parameter int DEBOUNCE_CYCLES = 245_760 // 20 ms at 12.288 MHZ
)(
    input  logic             clk,
    input  logic             n_rst,
    input  logic [3:0]       key_n, // raw key pins, active-low
    output logic [3:0][31:0] ftw, //ftw[i] = tuning word for button i's voice
    output logic [3:0]       note_on // note_on[i] = 1 while button i is held
);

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
            note_on <= '0;
            for (int i = 0; i<4; i++) count[i] <= '0;
        end else begin
            for (int i=0; i<4; i++) begin
                if (sync2[i] == note_on[i])
                count[i] <= '0;
                else if (count[i] == LAST) begin
                    note_on[i] <= sync2[i];
                    count[i]  <= '0;
                end else
                    count[i] <= count[i] + 1'b1;
            end
        end
    end

    //Note select
    assign ftw[0] = `CALCULATE_PHASE_INCREMENT(440.0);
    assign ftw[1] = `CALCULATE_PHASE_INCREMENT(550.0);
    assign ftw[2] = `CALCULATE_PHASE_INCREMENT(660.0);
    assign ftw[3] = `CALCULATE_PHASE_INCREMENT(825.0);
endmodule
