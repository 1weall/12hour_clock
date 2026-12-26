module top_clock(
    input clk,
    input reset,
    output [7:0] hours,
    output [7:0] minutes,
    output [7:0] seconds,
    output pm
);
    wire sec_done;
    wire min_done;

    //1. Seconds Counter (00 - 59) - always enabled
    mod60_counter sec_cnt(
        .clk(clk),
        .reset(reset),
        .enable(1'b1),
        .rollover(sec_done),
        .q(seconds)
    );

    //2. Minutes Counter (00 - 59) - tocks when seconds hit 59
    mod60_counter min_cnt(
        .clk(clk),
        .reset(reset),
        .enable(sec_done),
        .rollover(min_done),
        .q(minutes)
    );

    //3. Hours Counter (01 to 12 + AM/PM) ticks when minutes and seconds hit  59:59
    hour_counter hr_cnt(
        .clk(clk),
        .reset(reset),
        .enable(min_done),
        .pm(pm),
        .q(hours)
    );





endmodule