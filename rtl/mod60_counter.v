module mod60_counter(input clk, input reset, input enable, output rollover,  output [7:0] q);

wire tens_ena;

assign tens_ena = enable && (q[3:0]==9);
assign rollover = tens_ena && (q[7:4]==5);

bcd_counter #(.MAX(9))  ones(.clk(clk), .reset(reset), .ena(enable), .q(q [3:0]));
bcd_counter #(.MAX(5)) tens(.clk(clk), .reset(reset), .ena(tens_ena), .q(q[7:4]));

endmodule

module bcd_counter #(parameter MAX = 9) (input clk, input reset, input ena, output reg [3:0] q);

    always@(posedge clk) begin 
        if(reset) begin 
            q<=0;
        end

        else if(ena) begin 
            if(q==MAX) begin 
                q<=0;
            end
            else begin 
                q<=q+1;
            end
        end
    end

endmodule