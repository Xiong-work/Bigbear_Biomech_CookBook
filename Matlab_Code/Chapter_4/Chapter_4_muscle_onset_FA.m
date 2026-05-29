%%% Xiong Zhao 2020-8-23 %%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% extract the EMG from the mat file and process/sort them into left/right side
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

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

%%%%% Xiong Zhao 2020-8-23 %%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% extract the EMG from the mat file and process/sort them into left/right side
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

close all;
clear all;
clc;

%% LBP participants data
Pathname = ('E:\Xiong\Biomech\');
cd (Pathname);

%% looking for the files in the directory
names = dir('*.mat');
names = {names.name};

% extract emg from each channel;
for i = 1: length(names)
    
fs = 2000; % sampling frequency 2000 Hz
data = load (names{i});
fields = fieldnames(data);
EMG = getfield(data, fields{1},'movements','sources','signals');

% Left side
LES =  processemg(EMG.signal_1.data, fs, 3, 4);
LMF =  processemg(EMG.signal_3.data, fs, 3, 4);
LD =   processemg(EMG.signal_5.data, fs, 3, 4);
LB =   processemg(EMG.signal_7.data, fs, 3, 4);

ProcessedLeftSide = [LES, LMF, LD, LB];
save(char(strcat('Processed_Left_',fields{1})),'ProcessedLeftSide');
writematrix(ProcessedLeftSide,char(strcat('Processed_Left_',fields{1},'.csv')));

% Right side
RES =  processemg(EMG.signal_2.data, fs, 3, 4);
RMF =  processemg(EMG.signal_4.data, fs, 3, 4);
RD =   processemg(EMG.signal_6.data, fs, 3, 4);
RB =   processemg(EMG.signal_8.data, fs, 3, 4); 

ProcessedRightSide = [RES, RMF, RD, RB];
save(char(strcat('Processed_Right_',fields{1})),'ProcessedRightSide');
writematrix(ProcessedRightSide,char(strcat('Processed_Right_',fields{1},'.csv')));
end

%% onset-detection test

data = ProcessedLeftSide(:,1);
[Indecis,TKO,Start_point] = emg_onset_detection(data,3,50,10,1);

%%
*** Add File: e:\Xiong\Biomech\Cookbook&Media\Bigbear_Biomech_CookBook\Matlab_Code\Chapter_4\Chapter_4_sao_cao_zuo.m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%  Author: Xiong Zhao    %%%%%%%%
%%%%%%  Date: May 16th 2020   %%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all;
clear all;
clc;
% get the MVC of the participant
%% The first setp:
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  heads up: you want to set the path first: so just search on you PC/laptop
%  by the name "set Matlab path" and click on it. Then open up the trial you
%  want to run the script on. If this does work the way it should be, then
%  just go to the Vicon directory and mannually set the path.
%  C:\Program Files (x86)\Vicon\Nexus2.10\SDK\Matlab (Vicon path on my PC)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% link Nexus and Matlab(requires internet conection though )
vicon = ViconNexus;
% YOU CAN ALWAYS USE vicon.DisplayCommandList and vicon.DisplayCommandHelp function to check all the
% valid built-in commends in this kit.

% grab subject name(s)
SubjectName = vicon.GetSubjectNames;

% Import RTH1 and RTH3 marker trajectories
% Input = Subject name, marker name
% Output = Trajectory data X, Y, Z & E
[RTH1(:,1),RTH1(:,2),RTH1(:,3),RTH1(:,4)] = vicon.GetTrajectory(SubjectName{1},'RTH1');
[RTH3(:,1),RTH3(:,2),RTH3(:,3),RTH3(:,4)] = vicon.GetTrajectory(SubjectName{1},'RTH3');

% Create a virtual marker half way between RTH1 and RTH3
RTHMid = ((RTH1(:,1:3)+RTH3(:,1:3))/2)';
exists = logical(min(RTH1(:,4),RTH3(:,4)));

% Put RTHMid virtual marker into the GCS of open trial
vicon.CreateModelOutput(SubjectName{1},'RTHMid','Modeled Markers',{'X', 'Y', 'Z'}, {'Length', 'Length', 'Length'});
vicon.SetModelOutput(SubjectName{1},'RTHMid', RTHMid, exists);

%%
vicon = ViconNexus;
SubjectName = vicon.GetSubjectNames;

% Import model data for right ankle
ModelOutput = {'RAnkleAngle', 'RAnkleMoments', 'RPowerAnkle'};

for i = 1:length(ModelOutput)
    [ModelData.Raw.(ModelOutput{i}), ModelData.Exists.(ModelOutput{i})] = vicon.GetModelOutput(SubjectName{1},ModelOutput{i});
end    

% Import event frames
Events.RightFS = vicon.GetEvents(SubjectName{1}, 'Right', 'Foot Strike');
Events.RightFO = vicon.GetEvents(SubjectName{1}, 'Right', 'Foot Off');

% Crop data to stance phase only
for i = 1:length(ModelOutput)
    for j = 1:length(Events.RightFO)
        ModelData.Cropped.(ModelOutput{i}).(strcat('StancePhase',num2str(j)))= ModelData.Raw.(ModelOutput{i})(:,Events.RightFS(j):Events.RightFO(j))';
    end
end