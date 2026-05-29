function startup_bigbear()
%STARTUP_BIGBEAR Add cookbook MATLAB paths and report potential name clashes.
%
% Run from Matlab_Code folder:
%   startup_bigbear

    rootDir = fileparts(mfilename('fullpath'));
    addpath(genpath(rootDir));

    % Known duplicate helper name across chapters.
    dups = which('normalize', '-all');
    if numel(dups) > 1
        warning('startup_bigbear:DuplicateNormalize', ...
            ['Multiple normalize.m files are on path. Prefer chapter-local execution ', ...
             'or call a chapter script from its own folder.']);
        disp('normalize.m candidates:');
        disp(dups);
    end

    fprintf('Bigbear MATLAB paths loaded from: %s\n', rootDir);
end
