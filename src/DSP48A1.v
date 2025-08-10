module DSP48A1(
    input [17:0] A, B, D, BCIN,
    input [47:0] PCIN, C,
    input [7:0] OPMODE,
    input clk, CARRYIN,
    input CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP,
    input RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP,
    output [17:0] BCOUT,
    output [47:0] PCOUT,
    output [47:0] P,
    output [35:0] M,
    output CARRYOUT,
    output CARRYOUTF
);

    // Parameters
    parameter A0REG = 1'b0, A1REG = 1'b1;
    parameter B0REG = 1'b0, B1REG = 1'b1;
    parameter CREG = 1'b1, DREG = 1'b1, MREG = 1'b1, PREG = 1'b1;
    parameter CARRYINREG = 1'b1, CARRYOUTREG = 1'b1, OPMODEREG = 1'b1;
    parameter CARRYINSEL = "OPMODE5";
    parameter B_INPUT = "DIRECT";
    parameter RSTTYPE = "SYNC";

    // Internal registers
    wire [17:0] A0_reg, A1_reg, B0_reg, B1_reg, D_reg;
    wire [47:0] C_reg;
    wire [7:0] OPMODE_reg;
    wire Carryin_reg;
    wire Carryout_reg;
    wire [17:0] B_mux;  // chooses between BCIN and B 
    wire [17:0] pre_add_sub;
    wire [17:0] B1_input;
    wire Carrycascade;
    wire [35:0] Multiply_out;
    reg [47:0] X_out, Z_out;
    wire [47:0] Post_add_sub;


    // Internal wires
    assign B_mux = (B_INPUT == "DIRECT") ? B : (B_INPUT == "CASCADE") ? BCIN : 18'd0;

    assign pre_add_sub = (OPMODE_reg[6]) ? (D_reg - B0_reg) : (D_reg + B0_reg);

    assign B1_input = (OPMODE_reg[4]) ? pre_add_sub : B0_reg;

    assign Carrycascade = (CARRYINSEL == "OPMODE5") ? OPMODE[5] : 
                       (CARRYINSEL == "CARRYIN") ? CARRYIN : 1'b0;

    assign Multiply_out = A1_reg * B1_reg;

    assign {Carryout_reg, Post_add_sub} = (OPMODE_reg[7])? (Z_out - (X_out + Carryin_reg)) : (Z_out + X_out + Carryin_reg); 


    // Output assignments
    assign BCOUT = B1_reg;
    assign CARRYOUTF = CARRYOUT;
    assign PCOUT = P;


    // =============================================
    // Register Instantiations
    // =============================================

    reg_mux #(.WIDTH(18), .RSTTYPE(RSTTYPE)) A0_REG(
        .clk(clk), .clk_en(CEA), .rst(RSTA), .din(A), .dout(A0_reg), .sel(A0REG)
    );

    reg_mux #(.WIDTH(18), .RSTTYPE(RSTTYPE)) A1_REG(
        .clk(clk), .clk_en(CEA), .rst(RSTA), .din(A0_reg), .dout(A1_reg), .sel(A1REG)
    );

    reg_mux #(.WIDTH(18), .RSTTYPE(RSTTYPE)) B0_REG(
        .clk(clk), .clk_en(CEB), .rst(RSTB), .din(B_mux), .dout(B0_reg), .sel(B0REG)
    );

    reg_mux #(.WIDTH(18), .RSTTYPE(RSTTYPE)) B1_REG(
        .clk(clk), .clk_en(CEB), .rst(RSTB), .din(B1_input), .dout(B1_reg), .sel(B1REG)
    );

    reg_mux #(.WIDTH(18), .RSTTYPE(RSTTYPE)) D_REG(
        .clk(clk), .clk_en(CED), .rst(RSTD), .din(D), .dout(D_reg), .sel(DREG)
    );

    reg_mux #(.WIDTH(48), .RSTTYPE(RSTTYPE)) C_REG(
        .clk(clk), .clk_en(CEC), .rst(RSTC), .din(C), .dout(C_reg), .sel(CREG)
    );

    reg_mux #(.WIDTH(8), .RSTTYPE(RSTTYPE)) OPMODE_REG(
        .clk(clk), .clk_en(CEOPMODE), .rst(RSTOPMODE), .din(OPMODE), .dout(OPMODE_reg), .sel(OPMODEREG)
    );

    reg_mux #(.WIDTH(1), .RSTTYPE(RSTTYPE)) CARRYIN_REG(
        .clk(clk), .clk_en(CECARRYIN), .rst(RSTCARRYIN), .din(Carrycascade), .dout(Carryin_reg), .sel(CARRYINREG)
    );

    reg_mux #(.WIDTH(36), .RSTTYPE(RSTTYPE)) M_REG(
        .clk(clk), .clk_en(CEM), .rst(RSTM), .din(Multiply_out), .dout(M), .sel(MREG)
    );

    reg_mux #(.WIDTH(48), .RSTTYPE(RSTTYPE)) P_REG(
        .clk(clk), .clk_en(CEP), .rst(RSTP), .din(Post_add_sub), .dout(P), .sel(PREG)
    );

    reg_mux #(.WIDTH(1), .RSTTYPE(RSTTYPE)) CARRYOUT_REG(
        .clk(clk), .clk_en(CECARRYIN), .rst(RSTCARRYIN), .din(Carryout_reg), .dout(CARRYOUT), .sel(CARRYINREG)
    );

    
    // ALU X and Z muxes + ALU operation
    always @(*) begin
        // X Mux
        case ({OPMODE_reg[1],OPMODE_reg[0]})
            2'b00: X_out = 48'd0;
            2'b01: X_out = {12'd0, M};
            2'b10: X_out = PCOUT;
            2'b11: X_out = {D_reg[11:0], A1_reg, B1_reg};
        endcase
        // Z Mux
        case ({OPMODE_reg[3],OPMODE_reg[2]})
            2'b00: Z_out = 48'd0;
            2'b01: Z_out = PCIN;
            2'b10: Z_out = P;
            2'b11: Z_out = C_reg;
        endcase
    end


    // Debug display
    always @(posedge clk) begin
        $display("Time = %0t A0 = %0h, B0 = %0h, CARRYIN = %0b A1 = %0h, B1 = %0h, M = %0h, OPMODE = %b, P = %0h", 
          $time, A0_reg, B0_reg, Carryin_reg, A1_reg, B1_reg, M, OPMODE_reg, P);

    end

endmodule
