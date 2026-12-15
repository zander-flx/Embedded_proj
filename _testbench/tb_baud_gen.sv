//Testbench for baud_gen.sv
`timescale 1ns/1ps

module tb_baud_gen;
    // Parameters
    parameter int CLK_FREQ = 50_000_000;     // clock frequency in Hz
    parameter int BAUD_RATE = 115_200;       // baud rate in bits per second
    parameter int OVERSAMPLE = 1;            // oversampling factor

    // Signals
    logic clk = 0;
    logic rst_n = 0;
    logic tick;

    // Clock generation
    always #10 clk = ~clk;                      // Generate a clock with a period of 20 ns (50 MHz)

    // Instantiate the baud_gen module
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(OVERSAMPLE)
    ) dut ( 
        .clk(clk),
        .rst_n(rst_n),
        .tick(tick)
    );


    //count ticks
    int clock_count = 0;

    always @(posedge clk) begin
        if(!rst_n) clock_count = 0;
        else if(tick) begin
            $display("tick at %0d ns, %0d ticks", $time, clock_count);
            clock_count = 1;
        end
        else clock_count = clock_count + 1;
    end

    //test sequence
    initial begin
        #50 rst_n = 1;
        #50_000;                    //runs at 50 microseconds
        $stop;
    end 

endmodule