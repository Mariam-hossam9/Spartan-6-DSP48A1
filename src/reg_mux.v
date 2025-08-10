module reg_mux(clk, clk_en, rst, din, dout, sel);

    parameter WIDTH = 1;
    parameter RSTTYPE = "SYNC";

    input clk; 
    input clk_en;
    input rst;
    input sel;
    input [WIDTH-1:0] din;
    output [WIDTH-1:0] dout;
    
    reg [WIDTH-1:0] reg_data;
    
    generate
        if (RSTTYPE == "SYNC") begin
            always @(posedge clk) begin
                if (rst)
                    reg_data <= {WIDTH{1'b0}};
                else if (clk_en)
                    reg_data <= din;
            end
        end else begin // ASYNC
            always @(posedge clk or posedge rst) begin
                if (rst)
                    reg_data <= {WIDTH{1'b0}};
                else if (clk_en)
                    reg_data <= din;
            end
        end
    endgenerate
    
    assign dout = sel ? din : reg_data;
endmodule