module tb_DSP48A1();
    reg [17:0] A, B, D, BCIN;
    reg [47:0] PCIN, C;
    reg [7:0] OPMODE;
    reg clk;
    reg CARRYIN;
    reg CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;
    reg RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;
    wire [17:0] BCOUT;
    wire [47:0] PCOUT;
    wire [47:0] P;
    wire [35:0] M;
    wire CARRYOUT;
    wire CARRYOUTF;

    reg [47:0] P_expected;
    reg [47:0] PCOUT_expected;
    reg [35:0] M_expected;
    reg [17:0] BCOUT_expected;
    reg CARRYOUT_expected;
    reg CARRYOUTF_expected;
    

    DSP48A1 DUT (
        .A(A), 
        .B(B), 
        .D(D), 
        .BCIN(BCIN),
        .PCIN(PCIN), 
        .C(C), 
        .OPMODE(OPMODE),
        .clk(clk), 
        .CARRYIN(CARRYIN),
        .CEA(CEA), 
        .CEB(CEB), 
        .CEC(CEC), 
        .CECARRYIN(CECARRYIN),
        .CED(CED), 
        .CEM(CEM), 
        .CEOPMODE(CEOPMODE), 
        .CEP(CEP),
        .RSTA(RSTA), 
        .RSTB(RSTB), 
        .RSTC(RSTC), 
        .RSTCARRYIN(RSTCARRYIN),
        .RSTD(RSTD), 
        .RSTM(RSTM), 
        .RSTOPMODE(RSTOPMODE), 
        .RSTP(RSTP),
        .BCOUT(BCOUT),
        .PCOUT(PCOUT),
        .P(P),
        .M(M),
        .CARRYOUT(CARRYOUT),
        .CARRYOUTF(CARRYOUTF)
    );
    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    initial begin
        A = 0; B = 0; D = 0; BCIN = 0;
        PCIN = 0; C = 0; OPMODE = 0;
        CARRYIN = 0;
        {CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP} = 8'b11111111;
        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 8'd0;

        @(negedge clk);
       // === 2.1 Reset Operation Functionality ===
        $display("\n--- Reset Operation ---");

        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 8'b11111111;

        repeat(1) @(negedge clk);

        if (BCOUT !== 0 || P !== 0 || M !== 0 || CARRYOUT !== 0)
            $display("FAIL: Async Clear -> BCOUT=%0d P=%0d M=%0d CARRYOUT=%0d",
                    BCOUT, P, M, CARRYOUT);
        else
            $display("PASS: Async Clear -> All outputs reset properly");

        // === 2.2 DSP Path 1 Functionality ===
        $display("\n--- DSP Path 1 Operation ---");

        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 8'd0;
        {CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP} = 8'b11111111;
        A = 18'd20;
        B = 18'h00A;         
        C = 48'h000000015E;  
        D = 18'h019;         
        OPMODE = 8'b11011101;
        BCIN = $random;
        PCIN = $random;
        CARRYIN = $random;

        repeat(4) @(negedge clk);

        BCOUT_expected = 18'hf;         
        M_expected  = 36'h12c;        
        P_expected   = 48'h32;  
        PCOUT_expected = 48'h32;
        CARRYOUT_expected =0;
        CARRYOUTF_expected = 0;

        if (P !== P_expected || M !== M_expected || BCOUT !== BCOUT_expected || CARRYOUT !== CARRYOUT_expected)
            $display("FAIL: Mismatch: P=%0h (exp %0h), M=%h (exp %0h), BCOUT=%0h (exp %0h), CARRYOUT =%0h",
                    P, P_expected, M, M_expected, BCOUT, BCOUT_expected, CARRYOUT);
        else
            $display("PASS: Outputs match expected values");
            
    

        // === 2.3 DSP Path 2 Operation ===
        $display("\n--- DSP Path 2 Operation ---");
        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 0;
        {CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP} = 8'b11111111; 
        A = 20; 
        B = 10; 
        C = 350; 
        D = 25;
        OPMODE = 8'b00010000;  
        BCIN = $random;
        PCIN = $random;
        CARRYIN = $random;
        BCOUT_expected     = 18'h023; 
        M_expected         = 36'h02BC; 
        P_expected         = 0;       
        PCOUT_expected     = 0;
        CARRYOUT_expected  = 0;
        CARRYOUTF_expected = 0;

        repeat(3) @(negedge clk); 

        if (BCOUT !== BCOUT_expected || M !== M_expected)
            $display("FAIL: BCOUT=%h (exp %h), M=%h (exp %h)",
                    BCOUT, BCOUT_expected, M, M_expected);
        else
            $display("PASS: Path 2 outputs match expected values");

        // === 2.4 DSP Path 3 Operation ===
        $display("\n--- DSP Path 3 Operation ---");

        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 0;
        {CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP} = 8'b11111111;

        A = 20; 
        B = 10; 
        C = 350; 
        D = 25;
        OPMODE = 8'b00001010; 
        BCIN = $random;
        PCIN = $random;
        CARRYIN = $random;
        BCOUT_expected     = 18'h00A;  
        M_expected         = 36'h00C8; 
        P_expected         = 0;        
        PCOUT_expected     = 0;
        CARRYOUT_expected  = 0;
        CARRYOUTF_expected = 0;

        repeat(3) @(negedge clk);

        if (BCOUT !== BCOUT_expected || M !== M_expected)
            $display("FAIL: BCOUT=%h (exp %h), M=%h (exp %h)",
                    BCOUT, BCOUT_expected, M, M_expected);
        else
            $display("PASS: Path 3 outputs match expected values");

        // === 2.5 DSP Path 4 Operation ===
        $display("\n--- DSP Path 4 Operation ---");

        {RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP} = 0;
        {CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP} = 8'b11111111;
        A = 5; 
        B = 6; 
        C = 350; 
        D = 25; 
        PCIN = 48'd3000;
        OPMODE = 8'b10100111;  
        BCIN = $random;
        CARRYIN = $random;  
        BCOUT_expected     = 18'h006; 
        M_expected         = 36'h001E; 
        P_expected = 48'hfe6fffec0bb1;
        PCOUT_expected     = P_expected;
        CARRYOUT_expected  = 1;  
        CARRYOUTF_expected = 1;

        repeat(3) @(negedge clk);

        if (P !== P_expected || M !== M_expected || BCOUT !== BCOUT_expected)
            $display("FAIL: P=%h (exp %h), M=%h (exp %h), BCOUT=%h (exp %h)",
                    P, P_expected, M, M_expected, BCOUT, BCOUT_expected);
        else
            $display("PASS: Path 4 outputs match expected values");

        $stop;
    end
    
endmodule