/*
=================================================================================
                            BAUD RATE GENERATOR
=================================================================================
DESCRIPTION:
    this generates a "tick" pulse that is high for 1one clock cycle 
    (20 ns at 50 MHz).

    OVERSAMPLE = 1  : 1 tck per bit     (used by uart_tx)
    OVERSAMPLE = 16 : 16 tck per bit    (used by uart_rx, samples at the 8th tick)

Design Engineer:
    Felixander B. Doloso

Date:
    15 December 2026
---------------------------------------------------------------------------------
*/
module baud_gen #(
    parameter int CLK_FREQ = 50_000_000, // clock frequency in Hz
    parameter int BAUD_RATE = 115_200,    // baud rate in bits per
    parameter int OVERSAMPLE = 1
)

//Ports
(
    input   logic   clk,        // clock input
    input   logic   rst_n,      // reset input
    output  logic   tick        // tick output
); 

    // local parameters
    localparam int DIVISOR = CLK_FREQ / (BAUD_RATE * OVERSAMPLE);
    localparam int COUNTER_WIDTH = $clog2(DIVISOR);

    // internal signals
    logic [COUNTER_WIDTH-1:0] clock_counter;    //clock counter for generating tick

    // counter logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clock_counter <= 0;
            tick <= 0;
        end else begin
            if (clock_counter == DIVISOR - 1) begin
                clock_counter <= 0;
                tick <= 1;
            end else begin
                clock_counter <= clock_counter + 1;
                tick <= 0;
            end
        end
    end

endmodule