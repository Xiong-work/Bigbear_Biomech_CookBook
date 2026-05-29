function copiedFiles = prepare_sample_data()
%PREPARE_SAMPLE_DATA Stage key demo files into a unified Sample_Data folder.
%
% Output:
%   copiedFiles - table with source and destination paths for copied files.

    rootDir = fileparts(mfilename('fullpath'));
    outDir = fullfile(rootDir, 'Sample_Data');

    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end

    mappings = {
        fullfile('Chapter_1', 'Data', 'CalibrationGood.csv'), 'chapter1_calibration_good.csv';
        fullfile('Chapter_1', 'Data', 'Squat.csv'),           'chapter1_squat.csv';
        fullfile('Chapter_2', 'Gait_FP_Data.mat'),            'chapter2_gait_fp_data.mat';
        fullfile('Chapter_2', 'test data.csv'),               'chapter2_test_data.csv';
        fullfile('Chapter_2', 'test data2.csv'),              'chapter2_test_data_2.csv';
        fullfile('Chapter_3', 'freq_domain', 'TrunkData.mat'),'chapter3_trunk_data.mat'
    };

    srcList = strings(0, 1);
    dstList = strings(0, 1);

    for i = 1:size(mappings, 1)
        srcRel = mappings{i, 1};
        dstName = mappings{i, 2};

        srcAbs = fullfile(rootDir, srcRel);
        dstAbs = fullfile(outDir, dstName);

        if exist(srcAbs, 'file')
            copyfile(srcAbs, dstAbs);
            srcList(end+1, 1) = string(srcAbs); %#ok<AGROW>
            dstList(end+1, 1) = string(dstAbs); %#ok<AGROW>
        else
            warning('prepare_sample_data:MissingSource', 'Missing source file: %s', srcAbs);
        end
    end

    copiedFiles = table(srcList, dstList, 'VariableNames', {'Source', 'Destination'});
    fprintf('Prepared sample data in: %s\n', outDir);
    disp(copiedFiles);
end
