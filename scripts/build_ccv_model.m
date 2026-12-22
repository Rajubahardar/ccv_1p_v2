function mdlPath = build_ccv_model()
% BUILD_CCV_MODEL  Programmatically build 8-SCR single-phase blocking-mode
% cycloconverter (ccv_model.slx) using R2024b sps_lib Thyristors,
% PortHandles wiring, Discrete powergui (Ts=5e-6 s), and Stateflow.EMChart.

rootDir = fileparts(fileparts(mfilename('fullpath')));
mdlDir  = fullfile(rootDir, 'models');
if ~exist(mdlDir, 'dir'), mkdir(mdlDir); end

mdl     = 'ccv_model';
mdlPath = fullfile(mdlDir, [mdl '.slx']);

if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
load_system('simulink');
load_system('sps_lib');

new_system(mdl);
set_param(mdl, 'SolverType', 'Fixed-step', ...
               'Solver', 'FixedStepDiscrete', ...
               'FixedStep', '5e-6', ...
               'StartTime', '0.0', ...
               'StopTime', '0.30', ...
               'ReturnWorkspaceOutputs', 'on', ...
               'SaveTime', 'on', ...
               'TimeSaveName', 'tout', ...
               'SaveOutput', 'off', ...
               'AlgebraicLoopMsg', 'error', ...
               'SignalLogging', 'off');

% Store nominal parameters in Model Workspace so .slx runs standalone
mws = get_param(mdl, 'ModelWorkspace');
assignin(mws, 'Vrms',   230.0);
assignin(mws, 'Vin_pk', sqrt(2) * 230.0);
assignin(mws, 'f_in',   50.0);
assignin(mws, 'f_out',  10.0);
assignin(mws, 'R_load', 35.0);
assignin(mws, 'L_load', 47e-3);
assignin(mws, 'L_filt', 0.22e-3);
assignin(mws, 'R_filt', 0.1);
assignin(mws, 'C_filt', 4.7e-6);
assignin(mws, 'R_cf',   15.0);
assignin(mws, 't_dt',   500e-6);
assignin(mws, 'm_idx',  0.85);
assignin(mws, 'I_zc',   0.12);
assignin(mws, 'Ts_sim', 5e-6);

% Powergui (Discrete TBE at Ts = 5e-6 s)
pg = [mdl '/powergui'];
add_block('sps_lib/powergui', pg, 'Position', [30, 20, 125, 60]);
set_param(pg, 'SimulationMode', 'Discrete', ...
              'SampleTime', '5e-6', ...
              'SolverType', 'Tustin/Backward Euler (TBE)', ...
              'frequency', '50');

% AC Voltage Source (LConn=minus->N, RConn=plus->L) and Ground
ac = [mdl '/AC_Source'];
add_block('sps_lib/Sources/AC Voltage Source', ac, ...
    'Position', [70, 240, 110, 300], 'Orientation', 'up');
set_param(ac, 'Amplitude', 'Vin_pk', ...
              'Phase', '0', ...
              'Frequency', 'f_in', ...
              'SampleTime', '0', ...
              'Measurements', 'None');

gnd = [mdl '/Ground'];
add_block('sps_lib/Utilities/Ground', gnd, ...
    'Position', [78, 355, 102, 380], 'Orientation', 'down');

% 8x SCR Thyristors: Q1..Q4 = P1..P4 (Positive bridge), Q5..Q8 = N1..N4 (Negative bridge)
qPos = {
    [280, 130, 340, 170]; % Q1 (P1): L -> A
    [280, 210, 340, 250]; % Q2 (P2): N -> A
    [280, 290, 340, 330]; % Q3 (P3): B -> L
    [280, 370, 340, 410]; % Q4 (P4): B -> N
    [450, 130, 510, 170]; % Q5 (N1): L -> B
    [450, 210, 510, 250]; % Q6 (N2): N -> B
    [450, 290, 510, 330]; % Q7 (N3): A -> L
    [450, 370, 510, 410]; % Q8 (N4): A -> N
};
phQ = cell(8, 1);
for k = 1:8
    qb = sprintf('%s/Q%d', mdl, k);
    add_block('sps_lib/Power Electronics/Thyristor', qb, 'Position', qPos{k});
    set_param(qb, 'Ron', '0.02', ...
                  'Lon', '0', ...
                  'Vf',  '0.85', ...
                  'IC',  '0', ...
                  'Rs',  '100', ...
                  'Cs',  '0.1e-6');
    phQ{k} = get_param(qb, 'PortHandles');
    % Terminate measurement outport m cleanly regardless of boolean mask behavior
    if ~isempty(phQ{k}.Outport)
        tm = sprintf('%s/Term_Q%d', mdl, k);
        add_block('simulink/Sinks/Terminator', tm, ...
            'Position', [qPos{k}(3)+20, qPos{k}(2)+20, qPos{k}(3)+35, qPos{k}(2)+35]);
        phTm = get_param(tm, 'PortHandles');
        add_line(mdl, phQ{k}.Outport(1), phTm.Inport(1), 'autorouting', 'on');
    end
end

% Sensors
vInBlk = [mdl '/Vmeas_in'];
add_block('sps_lib/Sensors and Measurements/Voltage Measurement', vInBlk, ...
    'Position', [165, 250, 195, 290]);
phVin = get_param(vInBlk, 'PortHandles');

vBrBlk = [mdl '/Vmeas_bridge'];
add_block('sps_lib/Sensors and Measurements/Voltage Measurement', vBrBlk, ...
    'Position', [610, 260, 640, 300]);
phVbr = get_param(vBrBlk, 'PortHandles');

iBrBlk = [mdl '/Imeas_bridge'];
add_block('sps_lib/Sensors and Measurements/Current Measurement', iBrBlk, ...
    'Position', [610, 165, 640, 195]);
phIbr = get_param(iBrBlk, 'PortHandles');

% Output LC filter (Lf + Cf with 0.5 ohm MKP damping/ESR)
lfBlk = [mdl '/L_filt'];
add_block('sps_lib/Passives/Series RLC Branch', lfBlk, ...
    'Position', [690, 165, 760, 195]);
set_param(lfBlk, 'BranchType', 'RL', 'Resistance', 'R_filt', 'Inductance', 'L_filt');
phLf = get_param(lfBlk, 'PortHandles');

cfBlk = [mdl '/C_filt'];
add_block('sps_lib/Passives/Series RLC Branch', cfBlk, ...
    'Position', [805, 235, 835, 315], 'Orientation', 'down');
set_param(cfBlk, 'BranchType', 'RC', 'Resistance', 'R_cf', 'Capacitance', 'C_filt');
phCf = get_param(cfBlk, 'PortHandles');

vOutBlk = [mdl '/Vmeas_out'];
add_block('sps_lib/Sensors and Measurements/Voltage Measurement', vOutBlk, ...
    'Position', [885, 255, 915, 295]);
phVout = get_param(vOutBlk, 'PortHandles');

iLoadBlk = [mdl '/Imeas_load'];
add_block('sps_lib/Sensors and Measurements/Current Measurement', iLoadBlk, ...
    'Position', [885, 165, 915, 195]);
phIload = get_param(iLoadBlk, 'PortHandles');

rlBlk = [mdl '/RL_load'];
add_block('sps_lib/Passives/Series RLC Branch', rlBlk, ...
    'Position', [965, 235, 995, 315], 'Orientation', 'down');
set_param(rlBlk, 'BranchType', 'RL', 'Resistance', 'R_load', 'Inductance', 'L_load');
phRL = get_param(rlBlk, 'PortHandles');

% Electrical Node Connections (exact SPEC.md dual full-bridge map)
phAc  = get_param(ac, 'PortHandles');
phGnd = get_param(gnd, 'PortHandles');

% L: AC(+), Q1(a), Q3(k), Q5(a), Q7(k), Vmeas_in(+)
connect_node(mdl, [phAc.RConn(1), phQ{1}.LConn(1), phQ{3}.RConn(1), ...
                   phQ{5}.LConn(1), phQ{7}.RConn(1), phVin.LConn(1)]);
% N: AC(-), Ground, Q2(a), Q4(k), Q6(a), Q8(k), Vmeas_in(-)
connect_node(mdl, [phAc.LConn(1), phGnd.LConn(1), phQ{2}.LConn(1), phQ{4}.RConn(1), ...
                   phQ{6}.LConn(1), phQ{8}.RConn(1), phVin.LConn(2)]);
% OUT_A: Q1(k), Q2(k), Q7(a), Q8(a), Imeas_bridge(+), Vmeas_bridge(+)
connect_node(mdl, [phQ{1}.RConn(1), phQ{2}.RConn(1), phQ{7}.LConn(1), ...
                   phQ{8}.LConn(1), phIbr.LConn(1), phVbr.LConn(1)]);
% OUT_B: Q3(a), Q4(a), Q5(k), Q6(k), C_filt(-), RL_load(-), Vmeas_bridge(-), Vmeas_out(-)
connect_node(mdl, [phQ{3}.LConn(1), phQ{4}.LConn(1), phQ{5}.RConn(1), ...
                   phQ{6}.RConn(1), phCf.RConn(1), phRL.RConn(1), ...
                   phVbr.LConn(2), phVout.LConn(2)]);
% FLT_IN: Imeas_bridge(-) -> L_filt(L)
add_line(mdl, phIbr.RConn(1), phLf.LConn(1), 'autorouting', 'on');
% LOAD_A: L_filt(R), C_filt(+), Imeas_load(+), Vmeas_out(+)
connect_node(mdl, [phLf.RConn(1), phCf.LConn(1), phIload.LConn(1), phVout.LConn(1)]);
% LOAD_MID: Imeas_load(-) -> RL_load(+)
add_line(mdl, phIload.RConn(1), phRL.LConn(1), 'autorouting', 'on');

% Discrete Blocking-Mode Firing Controller (Stateflow.EMChart)
udVin = [mdl '/UD_vin'];
add_block('simulink/Discrete/Unit Delay', udVin, ...
    'Position', [120, 495, 155, 525], 'InitialCondition', '0', 'SampleTime', '5e-6');
phUdVin = get_param(udVin, 'PortHandles');

udIbr = [mdl '/UD_ibr'];
add_block('simulink/Discrete/Unit Delay', udIbr, ...
    'Position', [120, 535, 155, 565], 'InitialCondition', '0', 'SampleTime', '5e-6');
phUdIbr = get_param(udIbr, 'PortHandles');

clkBlk = [mdl '/Clock_5us'];
add_block('simulink/Sources/Digital Clock', clkBlk, ...
    'Position', [120, 575, 155, 605], 'SampleTime', '5e-6');
phClk = get_param(clkBlk, 'PortHandles');

constSpecs = {
    'C_fout',  'f_out',  615;
    'C_fin',   'f_in',   650;
    'C_tdt',   't_dt',   685;
    'C_midx',  'm_idx',  720;
    'C_Izc',   'I_zc',   755;
    'C_Ts',    'Ts_sim', 790;
};
phConsts = cell(size(constSpecs, 1), 1);
for i = 1:size(constSpecs, 1)
    cb = [mdl '/' constSpecs{i, 1}];
    add_block('simulink/Sources/Constant', cb, ...
        'Position', [100, constSpecs{i, 3}, 160, constSpecs{i, 3}+24], ...
        'Value', constSpecs{i, 2}, 'SampleTime', '5e-6');
    phConsts{i} = get_param(cb, 'PortHandles');
end

ctrlBlk = [mdl '/FiringCtrl'];
add_block('simulink/User-Defined Functions/MATLAB Function', ctrlBlk, ...
    'Position', [240, 490, 410, 815]);
rt = sfroot;
ch = rt.find('-isa', 'Stateflow.EMChart', 'Path', ctrlBlk);
if isempty(ch)
    error('build_ccv_model:NoEMChart', 'Could not locate Stateflow.EMChart for FiringCtrl.');
end
ch.Script = strjoin({
    'function g = firing_ctrl(v_in, i_br, t, f_out, f_in, t_dt, m_idx, I_zc, Ts)'
    '% 8-SCR blocking-mode single-phase cycloconverter gate controller'
    '% g = [Q1..Q8] = [P1, P2, P3, P4, N1, N2, N3, N4]'
    '%   P_POS: Q1,Q4  |  P_NEG: Q2,Q3  |  N_POS: Q5,Q8  |  N_NEG: Q6,Q7'
    'persistent st last_br dt_cnt'
    'if isempty(st)'
    '    st = 0;'
    '    last_br = 1;'
    '    dt_cnt = 1000;'
    'end'
    'g = zeros(8, 1);'
    '% Suppress unused-input lint while preserving voltage-polarity interface'
    'if isnan(v_in)'
    '    st = 0;'
    '    dt_cnt = 0;'
    '    return;'
    'end'
    ''
    '% Hard safety clamps per SPEC.md (fo/fi <= 0.40, t_dt >= 200 us)'
    'f_eff = min(max(f_out, 5.0), 0.40 * f_in);'
    'dt_bridge = max(t_dt, 200e-6);'
    'dt_pol = 200e-6;'
    ''
    '% Output reference polarity (desired bridge)'
    's_out = sin(2.0 * pi * f_eff * t);'
    'if s_out >= 0.0'
    '    br_req = 1;'
    'else'
    '    br_req = -1;'
    'end'
    ''
    '% Mains polarity and half-cycle phase angle theta in [0, pi)'
    'ph_in = mod(2.0 * pi * f_in * t, 2.0 * pi);'
    'if ph_in < pi'
    '    pol_req = 1;'
    '    theta = ph_in;'
    'else'
    '    pol_req = -1;'
    '    theta = ph_in - pi;'
    'end'
    ''
    '% Arc-cosine phase control; stop gating ~446 us before zero crossing'
    'cos_a = min(max(m_idx * abs(s_out), 0.0), 0.966);'
    'alpha = acos(cos_a);'
    'theta_off = pi - 0.14;'
    'gate_win = (theta >= alpha) && (theta < theta_off);'
    ''
    'if br_req == 1'
    '    if pol_req == 1'
    '        tgt = 1;'
    '    else'
    '        tgt = 2;'
    '    end'
    'else'
    '    if pol_req == 1'
    '        tgt = 3;'
    '    else'
    '        tgt = 4;'
    '    end'
    'end'
    ''
    'if st == 0'
    '    dt_cnt = dt_cnt + 1;'
    '    if br_req ~= last_br'
    '        req_dt = dt_bridge;'
    '    else'
    '        req_dt = dt_pol;'
    '    end'
    '    if (dt_cnt * Ts >= req_dt) && (abs(i_br) < I_zc) && gate_win'
    '        st = tgt;'
    '        last_br = br_req;'
    '        dt_cnt = 0;'
    '    end'
    'else'
    '    if (st ~= tgt) || (~gate_win)'
    '        st = 0;'
    '        dt_cnt = 0;'
    '    end'
    'end'
    ''
    'switch st'
    '    case 1'
    '        g(1) = 1.0; g(4) = 1.0;'
    '    case 2'
    '        g(2) = 1.0; g(3) = 1.0;'
    '    case 3'
    '        g(5) = 1.0; g(8) = 1.0;'
    '    case 4'
    '        g(6) = 1.0; g(7) = 1.0;'
    '    otherwise'
    'end'
    'end'
}, newline);

phCtrl = get_param(ctrlBlk, 'PortHandles');
add_line(mdl, phVin.Outport(1), phUdVin.Inport(1), 'autorouting', 'on');
add_line(mdl, phIbr.Outport(1), phUdIbr.Inport(1), 'autorouting', 'on');
add_line(mdl, phUdVin.Outport(1), phCtrl.Inport(1), 'autorouting', 'on');
add_line(mdl, phUdIbr.Outport(1), phCtrl.Inport(2), 'autorouting', 'on');
add_line(mdl, phClk.Outport(1),   phCtrl.Inport(3), 'autorouting', 'on');
for i = 1:numel(phConsts)
    add_line(mdl, phConsts{i}.Outport(1), phCtrl.Inport(3 + i), 'autorouting', 'on');
end

% Demux 8 gate lines to Q1..Q8
dmxBlk = [mdl '/GateDemux'];
add_block('simulink/Signal Routing/Demux', dmxBlk, ...
    'Position', [475, 520, 485, 780], 'Outputs', '8');
phDmx = get_param(dmxBlk, 'PortHandles');
add_line(mdl, phCtrl.Outport(1), phDmx.Inport(1), 'autorouting', 'on');
for k = 1:8
    add_line(mdl, phDmx.Outport(k), phQ{k}.Inport(1), 'autorouting', 'on');
end

% Logging blocks (To Workspace)
logSpecs = {
    'Log_vin',   'v_in',     phVin.Outport(1),   [260, 440, 320, 464];
    'Log_ibr',   'i_bridge', phIbr.Outport(1),   [700, 105, 765, 129];
    'Log_vbr',   'v_bridge', phVbr.Outport(1),   [700, 290, 765, 314];
    'Log_vout',  'v_out',    phVout.Outport(1),  [950, 345, 1015, 369];
    'Log_iload', 'i_load',   phIload.Outport(1), [950, 115, 1015, 139];
    'Log_gctrl', 'g_ctrl',   phCtrl.Outport(1),  [530, 810, 595, 834];
};
for i = 1:size(logSpecs, 1)
    lb = [mdl '/' logSpecs{i, 1}];
    add_block('simulink/Sinks/To Workspace', lb, ...
        'Position', logSpecs{i, 4}, ...
        'VariableName', logSpecs{i, 2}, ...
        'SaveFormat', 'Timeseries', ...
        'MaxDataPoints', 'inf', ...
        'SampleTime', '5e-6');
    phLb = get_param(lb, 'PortHandles');
    add_line(mdl, logSpecs{i, 3}, phLb.Inport(1), 'autorouting', 'on');
end

% Diagram sanity check & save
set_param(mdl, 'SimulationCommand', 'update');
save_system(mdl, mdlPath);
close_system(mdl, 0);
fprintf('BUILT_OK: %s\n', mdlPath);
end

function connect_node(mdl, ports)
for k = 2:numel(ports)
    add_line(mdl, ports(1), ports(k), 'autorouting', 'on');
end
end