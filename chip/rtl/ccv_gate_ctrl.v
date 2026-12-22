`timescale 1us/1ns
module ccv_gate_ctrl #(
    parameter [15:0] DT_REQ_CYC = 16'd500
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       enable,
    input  wire       vin_pos,
    input  wire       iout_dir_pos,
    input  wire       zc_ok,
    input  wire [5:0] fout_req_hz,
    output reg  [5:0] fout_clamped_hz,
    output reg  [3:0] gate_p,
    output reg  [3:0] gate_n,
    output reg  [1:0] bridge_state,
    output reg        shoot_through_err
);
    localparam [15:0] DT_MIN_CYC  = 16'd200;
    localparam [15:0] DT_EFF_CYC  = (DT_REQ_CYC < DT_MIN_CYC) ? DT_MIN_CYC : DT_REQ_CYC;
    localparam [15:0] DT_LAST_CYC = DT_EFF_CYC - 16'd1;

    localparam [1:0] ST_OFF  = 2'd0;
    localparam [1:0] ST_POS  = 2'd1;
    localparam [1:0] ST_NEG  = 2'd2;
    localparam [1:0] ST_DEAD = 2'd3;

    reg [15:0] dt_cnt;
    reg [1:0]  next_bridge;

    wire both_on = (|gate_p) & (|gate_n);

    always @(posedge clk) begin
        if (!rst_n || !enable) begin
            bridge_state      <= ST_OFF;
            next_bridge       <= ST_OFF;
            dt_cnt            <= 16'd0;
            gate_p            <= 4'b0000;
            gate_n            <= 4'b0000;
            fout_clamped_hz   <= 6'd10;
            shoot_through_err <= 1'b0;
        end else begin
            if (fout_req_hz < 6'd5)
                fout_clamped_hz <= 6'd5;
            else if (fout_req_hz > 6'd20)
                fout_clamped_hz <= 6'd20;
            else
                fout_clamped_hz <= fout_req_hz;

            if (both_on)
                shoot_through_err <= 1'b1;

            case (bridge_state)
                ST_OFF: begin
                    gate_p <= 4'b0000;
                    gate_n <= 4'b0000;
                    dt_cnt <= 16'd0;
                    if (zc_ok) begin
                        next_bridge  <= iout_dir_pos ? ST_POS : ST_NEG;
                        bridge_state <= ST_DEAD;
                    end
                end

                ST_POS: begin
                    if (!iout_dir_pos && zc_ok) begin
                        gate_p       <= 4'b0000;
                        gate_n       <= 4'b0000;
                        next_bridge  <= ST_NEG;
                        dt_cnt       <= 16'd0;
                        bridge_state <= ST_DEAD;
                    end else begin
                        gate_n <= 4'b0000;
                        gate_p <= vin_pos ? 4'b1001 : 4'b0110;
                    end
                end

                ST_NEG: begin
                    if (iout_dir_pos && zc_ok) begin
                        gate_p       <= 4'b0000;
                        gate_n       <= 4'b0000;
                        next_bridge  <= ST_POS;
                        dt_cnt       <= 16'd0;
                        bridge_state <= ST_DEAD;
                    end else begin
                        gate_p <= 4'b0000;
                        gate_n <= vin_pos ? 4'b1001 : 4'b0110;
                    end
                end

                ST_DEAD: begin
                    gate_p <= 4'b0000;
                    gate_n <= 4'b0000;
                    if (dt_cnt >= DT_LAST_CYC) begin
                        if (zc_ok) begin
                            bridge_state <= next_bridge;
                            dt_cnt       <= 16'd0;
                        end
                    end else begin
                        dt_cnt <= dt_cnt + 16'd1;
                    end
                end

                default: begin
                    gate_p       <= 4'b0000;
                    gate_n       <= 4'b0000;
                    bridge_state <= ST_OFF;
                end
            endcase
        end
    end
endmodule
