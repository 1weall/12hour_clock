module hour_counter(input clk, input reset, input enable, output reg pm,  output reg [7:0] q);

    always@(posedge clk) begin 
        if(reset) begin 
            q <= 8'h12;
            pm <= 1'b0;
        end
        else if(enable) begin 
            case(q)
            8'h11: begin 
                q <= 8'h12;
                pm <= ~pm;
            end
            8'h12: q <= 8'h01;
            8'h09: q <= 8'h10;
            default: q <= q + 8'h01;
            endcase
        end
    end


endmodule

