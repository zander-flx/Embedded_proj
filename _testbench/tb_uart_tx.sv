//Testbench for uart_tx.sv
`timescale 1ns/1ps

module tb_uart_tx;
    // Parameters
    parameter int CLK_FREQ = 50_000_000;     // clock frequency in Hz
    parameter int BAUD_RATE = 115_200;       // baud rate in bits per second
    localparam int BIT_TIME = 8680;     //1 bit time in ns for 115200 baud rate

    // Signals
    logic clk           = 0;
    logic rst_n         = 0;
    logic [7:0] tx_data = 0;
    logic tx_start      = 0;
    logic tx_busy;
    logic tx_line;

    logic [7:0] rx_byte;                      // For monitoring the transmitted line

    // Data to be transmitted
    logic [7:0] data_list	[5] = '{8'h48, 8'h45, 8'h4C, 8'h4C, 8'h4F}; // "HELLO" in ASCII

    // Clock generation
    always #10 clk = ~clk;                      // Generate a clock with a period of 20 ns (50 MHz)

    // Instantiate the uart_tx module
    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut ( 
        .clk(clk),
        .rst_n(rst_n),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx_busy(tx_busy),
        .tx_line(tx_line)
    );

    //test sequence
    initial begin
        #50 rst_n = 1;

        // send 1 byte
        for(int i = 0; i < 5; i++) begin
            @(negedge clk);
            tx_data = data_list[i];

            //pulse tx_start for 1 clock cycle
            tx_start = 1;
            @(negedge clk);
            tx_start = 0;

            @(negedge tx_line);             //wait for the line to go LOW (start bit)

            //read at the middle of each bit time
            #(BIT_TIME/2);
            for(int _bit = 0; _bit < 8; _bit++) begin
                #(BIT_TIME);
                rx_byte[_bit] = tx_line;
            end

            $display("Byte %0d: tx_data = 0x%h, tx_line = 0x%h", i + 1, data_list[i], rx_byte);
            wait (tx_busy == 0);            //wait for the transmission to complete
        end

        #(BIT_TIME);
        $stop;
    end 

endmodule