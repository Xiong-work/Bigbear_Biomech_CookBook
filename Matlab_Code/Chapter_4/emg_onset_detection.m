function [indices,data_new,start_point] = emg_onset_detection(data, threshold, window_above, window_below,f)

%%% This function is created to automaticlly detect the onset/offset of
%%% a single channel EMG data offline. The detection mehtod is based on the
%%% amplitude-threshold method (TKE is also included in here).

%%% TKE: phi[y] = x^2[n] - x[n-1]*x[n+1]
%%% the break down of the inputs and outputs:
%%% 1. data: processed emg data (you can use my other function "processemg"
%%%    to do this);
%%% 2. threshold: the minimal amplitude which is proportional to the
%%%    ampltude to the baseline;
%%% 3. window_above: how many sample points needed to determine 'on'(50);
%%% 4. f: logical value -- 1 plot; 0 not;
%%% 5. window_below: same as 3 but for the 'off'(10);
%%% 6. indices: the indices of emg on/off in pair;
%%% 7. data_new: the TKOed emg data.
%%% 8. also returns the starting point you select.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Author: Xiong Zhao 2020-08-24 %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%Version 1.1.0 %%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%Last update 2020-09-16%%%%%%%%%

%% TKO the EMG data
% this function takes col. vecter.
squ1 = data(2:length(data)-1).^2;
oddi1 = data(1:length(data)-2);
eveni1 = data(3:length(data));
data_new = squ1 - (oddi1.*eveni1);
data_new = [data_new(1); data_new; data_new(length(data)-2)]; % make it the same length

%% the indices of all the data that is above the threshold
% try
%     plot(x)
%     [x,~] = ginput(1);
% catch ME
%     switch ME.identifier
%         case 'MATLAB:ginput:FigureDeletionPause'
%             warning('No desired starting point found.  Assigning a value of NaN.');
%             x = NaN;
%         otherwise
%             rethrow(ME)
%     end
% end

figure();
plot(data_new);
[start,~] = ginput(1);  % mannually select the starting point
close;
start = round(start);
start_point = start;

threshold = threshold*std(data_new(start:(start+400)));  % usually keep it 3 std of the baseline; 
indices_1 = find(data_new>=threshold);       % output the indices that qualify;

%% further clean up the indices;
index_ninf = [-inf; indices_1];             % kinda sort the data first;
index_inf =  [indices_1; inf];
indices_2 = horzcat(indices_1(diff(index_ninf)> window_below+1),indices_1(diff(index_inf)> window_below+1));

%% get the output
data_new = data_new;
indices = indices_2((indices_2(:,2)-indices_2(:,1))>= window_above-1,:);

%% plot section
if f
    figure();
    subplot(211);
    p0 = plot(data,'k-','LineWidth',2);hold on;
    % in case you don't have the vplot function
    x1 = indices(:,1);
    x1 = x1(:).';
    y = axis;
    p1 = plot([x1;x1],y(3:4),'g--'); % the 'on's 
    %
    x2 = indices(:,2);
    x2 = x2(:).';
    p2 = plot([x2;x2],y(3:4),'r--');hold off; % the 'off's
    %
    title('Indices on the Original EMG Data');
    ylabel('Amplitude'); 
    legend([p0(1) p1(1) p2(1)],'EMG','ON','OFF','Location','northwest');
    set(gca,'XTick',[]);
    axis tight;
    
    %
    subplot(212);
    plot(data_new,'k-','LineWidth',2);
    vplot(indices(:,1),'g--'); % just kiding
    vplot(indices(:,2),'r--');
    title('TKOed EMG Data');
    xlabel('# of Samples');
    axis tight;
    zoom on;
   
end