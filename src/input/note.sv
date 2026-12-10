 `include "synthesizer_pkg.sv"

module note_input #(
    parameter int DEBOUNCE_CYCLES = 245_760 // 20 ms at 12.288 MHZ
)(
    input  logic             clk,
    input  logic             n_rst,
    input  logic [3:0]       key_n, // raw key pins, active-low
    input  logic [3:0]       tone_sw, // tone switch pins, active-high
    input  logic [2:0]       chord_sw, // lfo switch pins, active-high
    output logic [3:0][31:0] ftw, //ftw[i] = tuning word for button i's voice
    output logic [3:0]       note_on // note_on[i] = 1 while button i is held
);

    localparam  int  CW = $clog2(DEBOUNCE_CYCLES);
    localparam  logic [CW-1:0] LAST = CW'(DEBOUNCE_CYCLES - 1);
    logic [31:0] root; // A4 frequency in Hz

    wire [48:0] minor_third_mult = (49'(root) * 49'd1229) + 49'd512;
    wire [48:0] tritone_mult     = (49'(root) * 49'd1440) + 49'd512;
    wire [48:0] minor_ninth      = (49'(root) * 49'd2185) + 49'd512;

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

    always_comb begin
        //Note select
    //Note select


    casez(tone_sw)
        4'b0001: begin
            root = 32'd100352; // G4 = 392.00 Hz * 256
            ftw[1] = `CALCULATE_PHASE_INCREMENT_Q8(minor_third_mult >> 10);
            ftw[2] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 1));
        end
        4'b0010: begin
            root = 32'd89403;  // F4 = 349.23 Hz * 256
            ftw[1] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 2));
            ftw[2] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 1));
        end
        4'b0100: begin
            root =  32'd84385;  // E4 = 329.63 Hz * 256
            ftw[1] = `CALCULATE_PHASE_INCREMENT_Q8(minor_third_mult >> 10);
            ftw[2] = `CALCULATE_PHASE_INCREMENT_Q8(tritone_mult >> 10);
        end
        4'b1000: begin 
            root = 32'd75177;  // D4 = 293.66 Hz * 256 
            ftw[1] = `CALCULATE_PHASE_INCREMENT_Q8(minor_third_mult >> 10);
            ftw[2] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 1));
        end
        default: 
        begin 
            root = 32'd112640; // A4 = 440.00 Hz * 256
            ftw[1] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 2));
            ftw[2] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 1));
        end
    endcase


    case (chord_sw) 
        3'b000: ftw[3] = tone_sw[2] ? `CALCULATE_PHASE_INCREMENT_Q8(minor_ninth >> 10) : `CALCULATE_PHASE_INCREMENT_Q8(root + root + (root >>> 2));
        3'b001: ftw[3] = `CALCULATE_PHASE_INCREMENT_Q8(root + root);
        3'b011: ftw[3] = `CALCULATE_PHASE_INCREMENT_Q8(root + (root >>> 1) + (root >>> 2) + (root >>> 3));
        default: ftw[3] = `CALCULATE_PHASE_INCREMENT_Q8(root + root + (root >>> 2));
    endcase

    end

    assign ftw[0] = `CALCULATE_PHASE_INCREMENT_Q8(root);
    
    
endmodule
