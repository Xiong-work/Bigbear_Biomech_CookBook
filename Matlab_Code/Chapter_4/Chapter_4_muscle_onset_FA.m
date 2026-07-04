%% Chapter 4: Batch EMG Processing + Onset Detection
% Xiong Zhao, 2020-08-23
%
% Loads every .mat file in this folder (or a folder you select), extracts
% 8 EMG channels per trial (4 left-side, 4 right-side), processes each
% channel with processemg.m, and saves the processed left/right EMG
% matrices next to the source file (.mat and .csv).
%
% Expected input structure per .mat file:
%   <trialField>.movements.sources.signals.signal_1 ... signal_8
% where signals 1,3,5,7 are the left-side channels and 2,4,6,8 are the
% right-side channels, in matching muscle order.

close all;
clear all;
clc;

scriptDir = fileparts(mfilename('fullpath'));
dataDir = scriptDir;
matFiles = dir(fullfile(dataDir, '*.mat'));

if isempty(matFiles)
    dataDir = uigetdir(scriptDir, 'Select folder containing Chapter 4 .mat files');
    if isequal(dataDir, 0)
        return;
    end
    matFiles = dir(fullfile(dataDir, '*.mat'));
end

if isempty(matFiles)
    error('No .mat files were found in the selected folder.');
end

% extract emg from each channel;
for i = 1:length(matFiles)

    fs = 2000; % sampling frequency 2000 Hz
    data = load(fullfile(dataDir, matFiles(i).name));
    fields = fieldnames(data);
    EMG = getfield(data, fields{1},'movements','sources','signals');

    % Left side
    LES =  processemg(EMG.signal_1.data, fs, 3, 4);
    LMF =  processemg(EMG.signal_3.data, fs, 3, 4);
    LD =   processemg(EMG.signal_5.data, fs, 3, 4);
    LB =   processemg(EMG.signal_7.data, fs, 3, 4);

    ProcessedLeftSide = [LES, LMF, LD, LB];
    save(fullfile(dataDir, char(strcat('Processed_Left_',fields{1}))), 'ProcessedLeftSide');
    writematrix(ProcessedLeftSide, fullfile(dataDir, char(strcat('Processed_Left_',fields{1},'.csv'))));

    % Right side
    RES =  processemg(EMG.signal_2.data, fs, 3, 4);
    RMF =  processemg(EMG.signal_4.data, fs, 3, 4);
    RD =   processemg(EMG.signal_6.data, fs, 3, 4);
    RB =   processemg(EMG.signal_8.data, fs, 3, 4);

    ProcessedRightSide = [RES, RMF, RD, RB];
    save(fullfile(dataDir, char(strcat('Processed_Right_',fields{1}))), 'ProcessedRightSide');
    writematrix(ProcessedRightSide, fullfile(dataDir, char(strcat('Processed_Right_',fields{1},'.csv'))));
end

%% onset-detection test

data = ProcessedLeftSide(:,1);
[Indecis,TKO,Start_point] = emg_onset_detection(data,3,50,10,1);
