classdef test_ccv_model < matlab.unittest.TestCase
    properties
        RootDir
    end
    methods (TestClassSetup)
        function setRoot(tc)
            tc.RootDir = fileparts(fileparts(mfilename('fullpath')));
        end
    end
    methods (Test)
        function testModelExistsAndLoads(tc)
            mdlPath = fullfile(tc.RootDir, 'models', 'ccv_model.slx');
            tc.verifyEqual(exist(mdlPath, 'file'), 2, 'ccv_model.slx missing.');
            load_system(mdlPath);
            c = onCleanup(@() close_system('ccv_model', 0));
            tc.verifyEqual(get_param('ccv_model/powergui', 'SimulationMode'), 'Discrete');
            tc.verifyEqual(get_param('ccv_model/powergui', 'SampleTime'), '5e-6');
            for k = 1:8
                qb = sprintf('ccv_model/Q%d', k);
                tc.verifyGreaterThan(getSimulinkBlockHandle(qb), 0, sprintf('Missing %s', qb));
            end
        end
        function testCornerCSVAndPhysics(tc)
            csvPath = fullfile(tc.RootDir, 'results', 'corner_sweep.csv');
            tc.verifyEqual(exist(csvPath, 'file'), 2, 'corner_sweep.csv missing.');
            T = readtable(csvPath);
            tc.verifyEqual(height(T), 6);
            tc.verifyTrue(all(T.Pass == 1));
            tc.verifyTrue(all(T.ShootThru == 0));
            tc.verifyTrue(all(T.MinDead_us >= 200.0));
            tc.verifyTrue(all(T.max_vsw_V < 504.0));
            tc.verifyTrue(all(T.max_vout_V < 504.0));
            tc.verifyTrue(all(T.fo_fi_ratio <= 0.40));
            tc.verifyGreaterThan(std(T.Vout_rms_V), 0.5);
            tc.verifyGreaterThan(max(T.Iout_rms_A) - min(T.Iout_rms_A), 1.0);
        end
        function testPlotsAndNominalCSVExist(tc)
            files = {
                fullfile(tc.RootDir, 'results', 'nominal_metrics.csv');
                fullfile(tc.RootDir, 'plots', 'ccv_nominal_waveforms.png');
                fullfile(tc.RootDir, 'plots', 'ccv_corner_comparison.png');
                fullfile(tc.RootDir, 'plots', 'ccv_interlock_zoom.png');
            };
            for i = 1:numel(files)
                d = dir(files{i});
                tc.verifyNotEmpty(d, ['Missing artifact: ' files{i}]);
                tc.verifyGreaterThan(d.bytes, 100, ['Empty artifact: ' files{i}]);
            end
        end
    end
end