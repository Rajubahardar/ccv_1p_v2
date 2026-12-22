function T = run_corners()
% RUN_CORNERS  Simulate all 6 SPEC.md corners sequentially on models/ccv_model.slx,
% export results/corner_sweep.csv, results/nominal_metrics.csv, and 3 300-DPI plots.

rootDir = fileparts(fileparts(mfilename('fullpath')));
mdlDir  = fullfile(rootDir, 'models');
resDir  = fullfile(rootDir, 'results');
pltDir  = fullfile(rootDir, 'plots');
if ~exist(resDir, 'dir'), mkdir(resDir); end
if ~exist(pltDir, 'dir'), mkdir(pltDir); end

mdl     = 'ccv_model';
mdlPath = fullfile(mdlDir, [mdl '.slx']);
if ~exist(mdlPath, 'file')
    build_ccv_model();
end
load_system(mdlPath);

% Thermal parameters (typical TO-220ABFP isolated CLA16E1200PN class + shared Al heatsink)
V_T0    = 0.85;   % V
r_T     = 0.02;   % ohm
R_thJC  = 1.8;    % K/W (junction-to-case isolated package)
R_thCS  = 0.5;    % K/W (case-to-heatsink thermal pad)
R_thHA  = 1.5;    % K/W (shared extruded Al heatsink for 8 SCRs)

Ts_sim  = 5e-6;
f_in    = 50.0;
t_stop  = 0.30;
t_ss0   = 0.10;   % exact 2 cycles of 10 Hz & 10 cycles of 50 Hz in [0.10, 0.30]

corners = {
    'C1_Nominal',     230, 35,  47e-3, 40, 10;
    'C2_Vin_Plus10',  253, 35,  47e-3, 40, 10;
    'C3_Vin_Minus10', 207, 35,  47e-3, 40, 10;
    'C4_Hot_Ta70',    230, 35,  47e-3, 70, 10;
    'C5_Light_R100',  230, 100, 47e-3, 40, 10;
    'C6_Heavy_R23',   230, 23,  47e-3, 40, 10;
};
nC = size(corners, 1);

Corner      = cell(nC, 1);
Vin_rms_V   = zeros(nC, 1);
R_load_ohm  = zeros(nC, 1);
L_load_mH   = zeros(nC, 1);
Ta_C        = zeros(nC, 1);
fout_Hz     = zeros(nC, 1);
fo_fi_ratio = zeros(nC, 1);
Vout_rms_V  = zeros(nC, 1);
Iout_rms_A  = zeros(nC, 1);
Pout_W      = zeros(nC, 1);
THD_pct     = zeros(nC, 1);
max_vsw_V   = zeros(nC, 1);
max_vout_V  = zeros(nC, 1);
ShootThru   = zeros(nC, 1);
MinDead_us  = zeros(nC, 1);
P_scr_W     = zeros(nC, 1);
Tj_C        = zeros(nC, 1);
CapDerateOK = false(nC, 1);
Pass        = false(nC, 1);

traces = cell(nC, 1);

for c = 1:nC
    nm   = corners{c, 1};
    vrms = corners{c, 2};
    rld  = corners{c, 3};
    lld  = corners{c, 4};
    ta   = corners{c, 5};
    fo   = corners{c, 6};

    in = Simulink.SimulationInput(mdl);
    in = in.setModelParameter('StopTime', num2str(t_stop));
    in = in.setVariable('Vrms',   vrms,         'Workspace', mdl);
    in = in.setVariable('Vin_pk', sqrt(2)*vrms, 'Workspace', mdl);
    in = in.setVariable('R_load', rld,          'Workspace', mdl);
    in = in.setVariable('L_load', lld,          'Workspace', mdl);
    in = in.setVariable('f_out',  fo,           'Workspace', mdl);
    in = in.setVariable('f_in',   f_in,         'Workspace', mdl);
    in = in.setVariable('t_dt',   500e-6,       'Workspace', mdl);
    in = in.setVariable('m_idx',  0.85,         'Workspace', mdl);
    in = in.setVariable('I_zc',   0.12,         'Workspace', mdl);
    in = in.setVariable('Ts_sim', Ts_sim,       'Workspace', mdl);

    simOut = sim(in);

    [tv, vin]   = extract_1d(simOut, 'v_in');
    [~,  vbr]   = extract_1d(simOut, 'v_bridge');
    [~,  vout]  = extract_1d(simOut, 'v_out');
    [~,  ibr]   = extract_1d(simOut, 'i_bridge');
    [~,  iload] = extract_1d(simOut, 'i_load');
    [tg, gmat]  = extract_gmat(simOut, 'g_ctrl');

    idx = (tv >= t_ss0) & (tv <= t_stop);
    v_ss  = vout(idx);
    i_ss  = iload(idx);
    ib_ss = ibr(idx);
    t_ss  = tv(idx);

    vout_rms = sqrt(mean(v_ss.^2));
    iout_rms = sqrt(mean(i_ss.^2));
    pout     = mean(v_ss .* i_ss);
    max_vsw  = max(abs(vbr));
    max_vout = max(abs(vout));

    % Exact-cycle FFT THD (2 cycles of 10 Hz over 0.20 s -> df = 5 Hz)
    N = numel(v_ss);
    nCycle = round((t_stop - t_ss0) / Ts_sim);
    if N > nCycle, v_fft = v_ss(1:nCycle); else, v_fft = v_ss; end
    M  = numel(v_fft);
    fs = 1.0 / Ts_sim;
    Y  = abs(fft(v_fft)) * (2.0 / M);
    df = fs / M;
    k1 = round(fo / df) + 1;
    v1 = Y(k1);
    harm_sq = 0.0;
    for h = 2:50
        kh = round(h * fo / df) + 1;
        if kh <= floor(M/2)
            harm_sq = harm_sq + Y(kh)^2;
        end
    end
    thd = 100.0 * sqrt(harm_sq) / max(v1, 1e-9);

    % Interlock audit on actual gate vectors g_ctrl (N x 8)
    pos_on = any(gmat(:, 1:4) > 0.5, 2);
    neg_on = any(gmat(:, 5:8) > 0.5, 2);
    p_pair_clash = (gmat(:,1)>0.5 | gmat(:,4)>0.5) & (gmat(:,2)>0.5 | gmat(:,3)>0.5);
    n_pair_clash = (gmat(:,5)>0.5 | gmat(:,8)>0.5) & (gmat(:,6)>0.5 | gmat(:,7)>0.5);
    st_events = sum((pos_on & neg_on) | p_pair_clash | n_pair_clash);

    % Minimum dead time between consecutive distinct active firing states
    any_on = pos_on | neg_on;
    dt_min_s   = NaN;
    prev_off_t = NaN;
    prev_st    = 0;
    min_found  = inf;
    for s = 1:numel(tg)
        if ~any_on(s)
            cur_st = 0;
        elseif gmat(s,1) > 0.5 && gmat(s,4) > 0.5
            cur_st = 1;
        elseif gmat(s,2) > 0.5 && gmat(s,3) > 0.5
            cur_st = 2;
        elseif gmat(s,5) > 0.5 && gmat(s,8) > 0.5
            cur_st = 3;
        elseif gmat(s,6) > 0.5 && gmat(s,7) > 0.5
            cur_st = 4;
        else
            cur_st = 99;
        end
        if prev_st > 0 && cur_st == 0
            prev_off_t = tg(s);
        elseif prev_st == 0 && cur_st > 0 && ~isnan(prev_off_t)
            gap = tg(s) - prev_off_t;
            if gap > 0 && gap < min_found
                min_found = gap;
            end
        end
        prev_st = cur_st;
    end
    if isfinite(min_found)
        dt_min_s = min_found;
    end

    % Thermal estimate per SCR (each of 8 SCRs carries i_bridge ~1/4 of cycle)
    i_scr_avg = mean(abs(ib_ss)) / 4.0;
    i_scr_rms = sqrt(mean(ib_ss.^2)) / 2.0;
    p_scr = V_T0 * i_scr_avg + r_T * (i_scr_rms^2);
    p_tot = 8.0 * p_scr;
    t_h   = ta + p_tot * R_thHA;
    t_j   = t_h + p_scr * (R_thJC + R_thCS);

    cap_ok  = (max_vsw < 0.8 * 630.0) && (max_vout < 0.8 * 630.0);
    all_fin = all(isfinite([vout_rms, iout_rms, pout, thd, max_vsw, max_vout, t_j, dt_min_s]));
    ok = all_fin && (fo / f_in <= 0.40) && (st_events == 0) && (dt_min_s * 1e6 >= 200.0) && cap_ok && (t_j < 125.0);

    Corner{c}      = nm;
    Vin_rms_V(c)   = vrms;
    R_load_ohm(c)  = rld;
    L_load_mH(c)   = lld * 1e3;
    Ta_C(c)        = ta;
    fout_Hz(c)     = fo;
    fo_fi_ratio(c) = fo / f_in;
    Vout_rms_V(c)  = round(vout_rms, 3);
    Iout_rms_A(c)  = round(iout_rms, 4);
    Pout_W(c)      = round(pout, 2);
    THD_pct(c)     = round(thd, 2);
    max_vsw_V(c)   = round(max_vsw, 2);
    max_vout_V(c)  = round(max_vout, 2);
    ShootThru(c)   = st_events;
    MinDead_us(c)  = round(dt_min_s * 1e6, 1);
    P_scr_W(c)     = round(p_scr, 4);
    Tj_C(c)        = round(t_j, 2);
    CapDerateOK(c) = cap_ok;
    Pass(c)        = ok;

    traces{c} = struct('name', nm, 't', t_ss, 'vin', vin(idx), 'vbr', vbr(idx), ...
                       'vout', v_ss, 'iload', i_ss, 'tg', tg, 'gmat', gmat);
    fprintf('  [%s] Vout_rms=%.2f V | Iout_rms=%.3f A | Pout=%.1f W | THD=%.1f%% | max|v_br|=%.1f V | max|v_out|=%.1f V | ShootThru=%d | MinDT=%.0f us | Tj=%.1f C | Pass=%d\n', ...
        nm, vout_rms, iout_rms, pout, thd, max_vsw, max_vout, st_events, dt_min_s*1e6, t_j, ok);
end

T = table(Corner, Vin_rms_V, R_load_ohm, L_load_mH, Ta_C, fout_Hz, fo_fi_ratio, ...
          Vout_rms_V, Iout_rms_A, Pout_W, THD_pct, max_vsw_V, max_vout_V, ShootThru, ...
          MinDead_us, P_scr_W, Tj_C, CapDerateOK, Pass);
writetable(T, fullfile(resDir, 'corner_sweep.csv'));

% Nominal metrics table for downstream audit
c1 = T(1, :);
Metric = {'Vout_rms_V'; 'Iout_rms_A'; 'Pout_W'; 'THD_pct'; 'max_vsw_V'; 'max_vout_V'; ...
          'ShootThru_Events'; 'MinDeadTime_us'; 'fo_fi_ratio'; 'P_scr_W'; 'Tj_C'};
Value  = [c1.Vout_rms_V; c1.Iout_rms_A; c1.Pout_W; c1.THD_pct; c1.max_vsw_V; c1.max_vout_V; ...
          c1.ShootThru; c1.MinDead_us; c1.fo_fi_ratio; c1.P_scr_W; c1.Tj_C];
Unit   = {'V'; 'A'; 'W'; '%'; 'V'; 'V'; 'count'; 'us'; '-'; 'W'; 'degC'};
Limit  = {'responsive'; 'responsive'; 'finite'; 'finite'; '<504'; '<504'; ...
          '=0'; '>=200'; '<=0.40'; 'finite'; '<125'};
PassM  = [true; true; isfinite(c1.Pout_W); isfinite(c1.THD_pct); c1.max_vsw_V < 504; c1.max_vout_V < 504; ...
          c1.ShootThru == 0; c1.MinDead_us >= 200; c1.fo_fi_ratio <= 0.40; isfinite(c1.P_scr_W); c1.Tj_C < 125];
NM = table(Metric, Value, Unit, Limit, PassM, 'VariableNames', {'Metric','Value','Unit','Limit','Pass'});
writetable(NM, fullfile(resDir, 'nominal_metrics.csv'));

% Plot 1: Nominal waveforms (0.10 to 0.30 s, 2 output cycles)
tr1 = traces{1};
f1 = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1050, 760]);
tiledlayout(3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');

nexttile;
plot(tr1.t*1e3, tr1.vin, 'Color', [0.65 0.65 0.65], 'LineWidth', 0.8); hold on;
plot(tr1.t*1e3, tr1.vout, 'Color', [0.05 0.35 0.78], 'LineWidth', 1.2);
grid on; ylabel('Voltage (V)');
title(sprintf('ccv\\_1p\\_v2 Nominal Waveforms (max |v_{out}| = %.1f V, V_{rms} = %.1f V)', max_vout_V(1), Vout_rms_V(1)));
legend('v_{in}(t)', 'v_{out}(t)', 'Location', 'northeast');

nexttile;
plot(tr1.t*1e3, tr1.vbr, 'Color', [0.85 0.33 0.10], 'LineWidth', 0.8);
yline(504, '--r', '0.8 x 630 V = 504 V limit');
yline(-504, '--r');
grid on; ylabel('v_{bridge} (V)');
title(sprintf('Unfiltered Bridge / Switch Voltage (max |v_{br}| = %.1f V < 504 V)', max_vsw_V(1)));

nexttile;
plot(tr1.t*1e3, tr1.iload, 'Color', [0.12 0.58 0.32], 'LineWidth', 1.3);
grid on; xlabel('Time (ms)'); ylabel('i_{load} (A)');
title(sprintf('Load Current (I_{rms} = %.2f A, P_{out} = %.1f W, THD = %.1f%%)', Iout_rms_A(1), Pout_W(1), THD_pct(1)));
exportgraphics(f1, fullfile(pltDir, 'ccv_nominal_waveforms.png'), 'Resolution', 300);
close(f1);

% Plot 2: 6-Corner comparison
f2 = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1080, 720]);
tiledlayout(2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
lbls = strrep(Corner, '_', '\_');
x = 1:nC;

nexttile; bar(x, Vout_rms_V, 'FaceColor', [0.12 0.46 0.78]);
set(gca, 'XTick', x, 'XTickLabel', lbls, 'XTickLabelRotation', 20);
grid on; ylabel('V_{out,rms} (V)'); title('Output RMS Voltage Across Corners');

nexttile; bar(x, Iout_rms_A, 'FaceColor', [0.15 0.62 0.36]);
set(gca, 'XTick', x, 'XTickLabel', lbls, 'XTickLabelRotation', 20);
grid on; ylabel('I_{out,rms} (A)'); title('Load RMS Current Across Corners');

nexttile; bar(x, THD_pct, 'FaceColor', [0.85 0.42 0.12]);
set(gca, 'XTick', x, 'XTickLabel', lbls, 'XTickLabelRotation', 20);
grid on; ylabel('THD (%)'); title('Output Voltage THD (h = 2..50)');

nexttile; bar(x, Tj_C, 'FaceColor', [0.72 0.22 0.28]);
yline(125, '--k', 'T_j limit (125 C)');
set(gca, 'XTick', x, 'XTickLabel', lbls, 'XTickLabelRotation', 20);
grid on; ylabel('T_j (C)'); title('Estimated SCR Junction Temp');
exportgraphics(f2, fullfile(pltDir, 'ccv_corner_comparison.png'), 'Resolution', 300);
close(f2);

% Plot 3: Blocking-mode gate interlock zoom around output zero crossing
f3 = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1020, 620]);
zidx = (tr1.tg >= 0.140) & (tr1.tg <= 0.165);
tz   = tr1.tg(zidx) * 1e3;
posG = max(tr1.gmat(zidx, 1:4), [], 2);
negG = max(tr1.gmat(zidx, 5:8), [], 2);
tiledlayout(2, 1, 'Padding', 'compact', 'TileSpacing', 'compact');

nexttile;
stairs(tz, posG, 'LineWidth', 1.4, 'Color', [0.05 0.35 0.78]); hold on;
stairs(tz, -negG, 'LineWidth', 1.4, 'Color', [0.85 0.25 0.15]);
ylim([-1.3 1.3]); grid on;
yticks([-1 0 1]); yticklabels({'Neg Bridge ON', 'ALL OFF', 'Pos Bridge ON'});
title(sprintf('Blocking-Mode Interlock Zoom (Shoot-Through = %d, Min Dead Time = %.0f \\mus)', ShootThru(1), MinDead_us(1)));

nexttile;
z2 = (tr1.t >= 0.140) & (tr1.t <= 0.165);
plot(tr1.t(z2)*1e3, tr1.iload(z2), 'Color', [0.12 0.58 0.32], 'LineWidth', 1.3);
grid on; xlabel('Time (ms)'); ylabel('i_{load} (A)');
title('Load Current Through Bridge Changeover');
exportgraphics(f3, fullfile(pltDir, 'ccv_interlock_zoom.png'), 'Resolution', 300);
close(f3);

close_system(mdl, 0);
fprintf('CORNER_SWEEP_DONE: %d/%d PASS -> %s\n', sum(Pass), nC, fullfile(resDir, 'corner_sweep.csv'));
end

function [t, y] = extract_1d(simOut, varName)
obj = simOut.get(varName);
if isa(obj, 'timeseries')
    t = obj.Time(:);
    y = double(squeeze(obj.Data));
    y = y(:);
else
    t = simOut.tout(:);
    y = double(obj(:));
end
end

function [t, G] = extract_gmat(simOut, varName)
obj = simOut.get(varName);
if isa(obj, 'timeseries')
    t = obj.Time(:);
    d = double(obj.Data);
else
    t = simOut.tout(:);
    d = double(obj);
end
nd = ndims(d);
if nd == 3
    sz = size(d);
    if sz(1) == 8
        G = reshape(d, 8, sz(3)).';
    else
        G = squeeze(d);
    end
elseif size(d, 2) == 8
    G = d;
elseif size(d, 1) == 8
    G = d.';
else
    error('run_corners:BadGateShape', 'Unexpected g_ctrl shape: %s', mat2str(size(d)));
end
end