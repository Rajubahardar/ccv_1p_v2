module dump_vcd;
  initial begin
    $dumpfile("D:/OpenClaw/.openclaw/workspace/ccv_1p_v2/chip/audit/ccv_gate_ctrl.vcd");
    $dumpvars(0, tb_ccv_gate_ctrl);
  end
endmodule
