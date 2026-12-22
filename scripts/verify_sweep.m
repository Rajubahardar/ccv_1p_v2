function ok = verify_sweep()
% VERIFY_SWEEP  Physics & safety assertions on results/corner_sweep.csv

rootDir = fileparts(fileparts(mfilename('fullpath')));
csvPath = fullfile(rootDir, 'results', 'corner_sweep.csv');
assert(exist(csvPath, 'file') == 2, 'verify_sweep:MissingCSV', 'corner_sweep.csv not found.');

T = readtable(csvPath);
assert(height(T) == 6, 'verify_sweep:RowCount', 'Expected 6 corners, got %d.', height(T));

assert(std(T.Vout_rms_V) > 0.5, 'verify_sweep:FrozenVout', 'Vout_rms_V appears frozen.');
assert((max(T.Iout_rms_A) - min(T.Iout_rms_A)) > 1.0, 'verify_sweep:FrozenIout', 'Iout_rms_A does not respond to R_load.');
assert((max(T.Tj_C) - min(T.Tj_C)) > 10.0, 'verify_sweep:FrozenTj', 'Tj_C does not respond to Ta/R_load.');
assert(all(isfinite(T.THD_pct)) && std(T.THD_pct) > 0.1, 'verify_sweep:BadTHD', 'THD_pct invalid or frozen.');

c1 = T(strcmp(T.Corner, 'C1_Nominal'), :);
c2 = T(strcmp(T.Corner, 'C2_Vin_Plus10'), :);
c3 = T(strcmp(T.Corner, 'C3_Vin_Minus10'), :);
c4 = T(strcmp(T.Corner, 'C4_Hot_Ta70'), :);
c5 = T(strcmp(T.Corner, 'C5_Light_R100'), :);
c6 = T(strcmp(T.Corner, 'C6_Heavy_R23'), :);

assert(c2.Vout_rms_V > c1.Vout_rms_V && c1.Vout_rms_V > c3.Vout_rms_V, ...
    'verify_sweep:VinMonotonicity', 'Vout_rms must increase with Vin.');
assert(c6.Iout_rms_A > c1.Iout_rms_A && c1.Iout_rms_A > c5.Iout_rms_A, ...
    'verify_sweep:LoadMonotonicity', 'Iout_rms must decrease as R_load increases.');
assert(c4.Tj_C > c1.Tj_C, 'verify_sweep:TaMonotonicity', 'Tj_C at Ta=70 C must exceed nominal.');

assert(all(T.fo_fi_ratio <= 0.40), 'verify_sweep:FreqRatio', 'fo/fi exceeds 0.40.');
assert(all(T.ShootThru == 0), 'verify_sweep:ShootThrough', 'Shoot-through gate overlap detected.');
assert(all(T.MinDead_us >= 200.0), 'verify_sweep:DeadTime', 'Dead time below 200 us minimum.');
assert(all(T.max_vsw_V < 504.0) && all(T.max_vout_V < 504.0), ...
    'verify_sweep:CapDerating', 'Peak bridge or output voltage >= 0.8*630 V.');
assert(all(T.Tj_C < 125.0), 'verify_sweep:ThermalLimit', 'SCR Tj >= 125 C.');
assert(all(T.Pass == 1), 'verify_sweep:CornerFail', 'One or more corners failed.');

ok = true;
fprintf('VERIFY_SWEEP_PASS: 6/6 corners physically responsive and within SPEC limits.\n');
end