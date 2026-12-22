`timescale 1us/1ns
module tb_ccv_gate_ctrl;
    reg        clk = 1'b0;
    reg        rst_n = 1'b0;
    reg        enable = 1'b0;
    reg        vin_pos = 1'b1;
    reg        iout_dir_pos = 1'b1;
    reg        zc_ok = 1'b1;
    reg  [5:0] fout_req_hz = 6'd10;

    wire [5:0] fout_nom, fout_clm;
    wire [3:0] gp_nom, gn_nom, gp_clm, gn_clm;
    wire [1:0] st_nom, st_clm;
    wire       err_nom, err_clm;

    integer errors = 0;
    integer shoot_events = 0;
    integer dt_nom_meas = 0;
    integer dt_clm_meas = 0;
    integer wait_i = 0;

    ccv_gate_ctrl #(.DT_REQ_CYC(16'd500)) dut_nom (
        .clk(clk), .rst_n(rst_n), .enable(enable),
        .vin_pos(vin_pos), .iout_dir_pos(iout_dir_pos),
        .zc_ok(zc_ok), .fout_req_hz(fout_req_hz),
        .fout_clamped_hz(fout_nom),
        .gate_p(gp_nom), .gate_n(gn_nom),
        .bridge_state(st_nom), .shoot_through_err(err_nom)
    );

    ccv_gate_ctrl #(.DT_REQ_CYC(16'd50)) dut_clamp (
        .clk(clk), .rst_n(rst_n), .enable(enable),
        .vin_pos(vin_pos), .iout_dir_pos(iout_dir_pos),
        .zc_ok(zc_ok), .fout_req_hz(fout_req_hz),
        .fout_clamped_hz(fout_clm),
        .gate_p(gp_clm), .gate_n(gn_clm),
        .bridge_state(st_clm), .shoot_through_err(err_clm)
    );

    always #0.5 clk = ~clk;

    always @(negedge clk) begin
        if (rst_n && enable) begin
            if (((|gp_nom) && (|gn_nom)) || ((|gp_clm) && (|gn_clm))) shoot_events = shoot_events + 1;
            if ((gp_nom[0] && gp_nom[1]) || (gp_nom[2] && gp_nom[3])) shoot_events = shoot_events + 1;
            if ((gn_nom[0] && gn_nom[1]) || (gn_nom[2] && gn_nom[3])) shoot_events = shoot_events + 1;
            if ((gp_clm[0] && gp_clm[1]) || (gp_clm[2] && gp_clm[3])) shoot_events = shoot_events + 1;
            if ((gn_clm[0] && gn_clm[1]) || (gn_clm[2] && gn_clm[3])) shoot_events = shoot_events + 1;
        end
    end

    initial begin
        repeat (5) @(negedge clk);
        rst_n = 1'b1;
        enable = 1'b1;

        fout_req_hz = 6'd2;
        repeat (2) @(negedge clk);
        if (fout_nom !== 6'd5) begin $display("FAIL: low clamp %0d", fout_nom); errors = errors + 1; end

        fout_req_hz = 6'd35;
        repeat (2) @(negedge clk);
        if (fout_nom !== 6'd20) begin $display("FAIL: high clamp %0d", fout_nom); errors = errors + 1; end

        fout_req_hz = 6'd10;
        repeat (560) @(negedge clk);
        if (gp_nom !== 4'b1001) begin $display("FAIL: expected P1+P4, got %b", gp_nom); errors = errors + 1; end

        vin_pos = 1'b0;
        repeat (2) @(negedge clk);
        if (gp_nom !== 4'b0110) begin $display("FAIL: expected P2+P3, got %b", gp_nom); errors = errors + 1; end

        zc_ok = 1'b0;
        iout_dir_pos = 1'b0;
        for (wait_i = 0; wait_i < 100; wait_i = wait_i + 1) begin
            @(negedge clk);
            if (|gn_nom) begin $display("FAIL: NEG fired while zc_ok=0"); errors = errors + 1; end
        end

        zc_ok = 1'b1;
        dt_nom_meas = 0;
        dt_clm_meas = 0;
        for (wait_i = 0; wait_i < 600; wait_i = wait_i + 1) begin
            @(negedge clk);
            if ((gp_nom == 4'b0000) && (gn_nom == 4'b0000)) dt_nom_meas = dt_nom_meas + 1;
            if ((gp_clm == 4'b0000) && (gn_clm == 4'b0000)) dt_clm_meas = dt_clm_meas + 1;
        end
        if (dt_nom_meas < 500) begin $display("FAIL: dt_nom=%0d < 500", dt_nom_meas); errors = errors + 1; end
        if (dt_clm_meas < 200) begin $display("FAIL: dt_clamp=%0d < 200", dt_clm_meas); errors = errors + 1; end
        if (gn_nom !== 4'b0110) begin $display("FAIL: expected N2+N3, got %b", gn_nom); errors = errors + 1; end
        if (err_nom || err_clm || shoot_events != 0) begin
            $display("FAIL: shoot_through=%0d err_nom=%b err_clm=%b", shoot_events, err_nom, err_clm);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("RTL_PASS: errors=0 dt_nom=%0dus dt_clamp=%0dus shoot_through=%0d", dt_nom_meas, dt_clm_meas, shoot_events);
        else
            $display("RTL_FAIL: errors=%0d dt_nom=%0dus dt_clamp=%0dus shoot_through=%0d", errors, dt_nom_meas, dt_clm_meas, shoot_events);
        $finish;
    end
endmodule
