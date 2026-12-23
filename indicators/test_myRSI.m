% test_myRSI.m
% All parameters can be changed and further adjusted
clear, clc, close all

% Relative path should be changed as specific to my computer file location
% adress = '' - to add path
FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);
FTSname = FTSname(1:13);
TimeFrame = 'Daily';
Currency = '€';
period = 14;
OHLC = "C";    
plotparam = 1;

RSI = myRSI(data, FTSname, TimeFrame, Currency, period, OHLC, plotparam);