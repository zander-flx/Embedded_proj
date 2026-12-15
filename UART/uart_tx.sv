/*
=================================================================================
                            UART TRANSMITTER
=================================================================================
DESCRIPTION:
    This UART transmitter supports a comunication format of 8 data bits, 
    1 start bit, 1 stop bit, and no parity.

Design Engineer:
    Felixander B. Doloso

Date:
    15 December 2026
---------------------------------------------------------------------------------
*/
module uart_tx #(
    parameter int CLK_FREQ  = 50_000_000,   // clock frequency in Hz
    parameter int BAUD_RATE = 115_200       // baud rate in bits per second
) 

//Ports
(
    input   logic   clk,            // clock input
    input   logic   rst_n,          // reset input
    input   logic   [7:0] tx_data,  // data input (8-bit)
    input   logic   tx_start,       // start signal
    output  logic   tx_busy,        // busy signal output
    output  logic   tx_line         // asynchronous serial output
);

    logic tick; // tick signal from baud_gen

    //Baud rate generator
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(1)
    ) u_baud (
        .clk(clk),
        .rst_n(rst_n),
        .tick(tick)
    );

    // State machine
    typedef enum logic {
        IDLE,   // line HIGH, waiting for tx_start signal
        SEND    // sending 10 data bits (start, 8-bit data, stop), one bit per tick
    } state_t;

    state_t state; //present state of the state machine

    logic [9:0] shift_reg; //shift register for the data being sent. Frame to send: {start, data[7:0], stop}
    logic [3:0] bit_index; //index for the bits being sent (0-9)

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            tx_busy     <= 0;
            tx_line     <= 1; // idle state is HIGH
            shift_reg   <= '1; // default value for shift register (10'b1_1111_1111_1)
            bit_index   <= '0;
        end else begin
            case (state)
                IDLE: begin
                    tx_line <= 1; // idle state is HIGH
                    if (tx_start) begin
                        shift_reg   <= {1'b1, tx_data, 1'b0}; // load shift register with start bit, data, and stop bit
                        bit_index   <= '0;
                        tx_busy     <= 1;
                        state       <= SEND;
                    end
                end

                SEND: begin
                    if (tick) begin // Implementation for sending data bits
                        tx_line <= shift_reg[0]; // send the least significant bit (start bit first)
                        shift_reg <= {1'b1, shift_reg[9:1]}; // shift the register to the left
                         // increment the bit index
                        if (bit_index == 9) begin
                            state <= IDLE; // all bits sent, go back to IDLE
                            tx_busy <= 0;
                        end else bit_index <= bit_index + 1;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
    
endmodule