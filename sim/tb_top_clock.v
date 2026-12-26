`timescale 1ns / 1ps

module tb_top_clock;

    // Testbench signals
    reg clk;
    reg reset;
    wire [7:0] hours;
    wire [7:0] minutes;
    wire [7:0] seconds;
    wire pm;

    // Instantiate your top-level clock
    top_clock uut (
        .clk(clk),
        .reset(reset),
        .hours(hours),
        .minutes(minutes),
        .seconds(seconds),
        .pm(pm)
    );

    // 1. Generate a clock (toggles every 5ns -> 10ns period = 1 simulated second)
    initial clk = 0;
    always #5 clk = ~clk;

    // 2. Drive reset and run simulation
    initial begin
        // Save waveform dump into build/ folder
        $dumpfile("build/dump.vcd");
        $dumpvars(0, tb_top_clock);

        // Hold reset high for 2 clock cycles, then release
        reset = 1;
        #20;
        reset = 0;

        // Run for 45,000 clock cycles (12.5 hours of simulated time)
        #450000;

        $display("Simulation finished at %02x:%02x:%02x %s",
                 hours, minutes, seconds, pm ? "PM" : "AM");
        $finish;
    end

    // Optional: Print to terminal right around midnight/noon rollover
    always @(posedge clk) begin
        if (!reset && minutes == 8'h59 && seconds >= 8'h58) begin
            $display("Time: %02x:%02x:%02x %s",
                     hours, minutes, seconds, pm ? "PM" : "AM");
        end
    end

endmodule