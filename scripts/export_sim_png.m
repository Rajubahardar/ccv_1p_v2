% Export ccv_model.slx to PNG for report_kit/figures/sim*.png
addpath(genpath(fullfile(matlabroot,'toolbox','physmod','powersys','library')));
mdl = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'models', 'ccv_model.slx');
load_system(mdl);
set_param('ccv_model','SimulationCommand','update');
% Print the model to PNG at high resolution
outFile = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'report_kit', 'figures', 'sim01_ccv_model_top.png');
try
    print('-sccv_model','-dpng','-r300',outFile);
    fprintf('PNG saved via print: %s\n', outFile);
catch ME
    fprintf('print failed: %s\n', ME.message);
    % Fallback: create figure and exportgraphics
    open_system('ccv_model');
    f = findall(0, 'Type', 'figure');
    if ~isempty(f)
        exportgraphics(f(end), outFile, 'Resolution', 300);
        fprintf('PNG saved via exportgraphics: %s\n', outFile);
        close(f(end));
    end
end
close_system('ccv_model',0);
fprintf('=== DONE ===\n');
exit;
