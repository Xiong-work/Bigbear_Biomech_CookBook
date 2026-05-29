function  output = processemg( EMGRAW, fs, LOWPASSRATE,NUMPASSES )

%%this function is created to process the emg data,the output should be the
%linear enveloped data 
%the input data should be raw emg data,samping rate,lowpass rate and the
%number of passes.

%% read in data
t = 0:1/fs:length(EMGRAW)*1/fs-1/fs;
%raw EMG data
figure();
subplot(5,1,1);
plot(t,EMGRAW);      %plot raw EMG data
xlabel('Time (s)');
title('Raw EMG Data');

%remove DC offset.
EMGDC = EMGRAW - mean(EMGRAW); %Remove DC offset
subplot(5,1,2);
plot(t,EMGDC);
xlabel('Time (s)');
title('EMG with DC Offset Removed');

%filter the noise
Wn1 = 20/(fs/2); %the band of cutoff frequency
Wn2 = 450/(fs/2); %the band of cutoff frequency
[b,a]= butter(NUMPASSES,[Wn1 Wn2],'bandpass'); % bandpass filter variables
EMGFILT = filtfilt(b,a,EMGDC); %apply bandpass filter to EMGDC
subplot(5,1,3);
plot(t,EMGFILT);
xlabel('Time (s)');
title('EMG Signal with Noise Removed');

%full-wave rectification
EMGFWR = abs(EMGFILT); %full-wave rectification of filtered data
subplot(5,1,4);
plot(t,EMGFWR);
xlabel('Time (s)');
title('EMG with Full-Wave Rectification');

%Linear Envelope
Wn = LOWPASSRATE/(fs/2);
[b,a] = butter(NUMPASSES,Wn,'low');
EMGLE = filtfilt(b,a,EMGFWR);
subplot(5,1,5);
plot(t,EMGLE);
xlabel('Time (s)');
title('Linear Envelope of EMG');

output = EMGLE;
end


