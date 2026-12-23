% test_myATR.m @ Sofiia Karnaukhova
% All parameters can be changed and further adjusted
clear, clc, close all

% Relative path should be changed as specific to my computer file location
%adress = '....' - to add relevant path
FTSname = 'BEIERSDORF AG ON_Daily.mat';
data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);
FTSname = FTSname(1:13);
TimeFrame = 'Daily';
Currency = '€';
period = 14;
plotparam = 1;

myATR(data, FTSname, TimeFrame, Currency, period, plotparam);