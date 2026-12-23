% Test mySuperTrend function
clear; clc; close all;

adress = '';
FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);
FTSname = FTSname(1:13);
period = 10;
multiplier = 3;

[SuperTrend, direction] = mySuperTrend(data, FTSname, 'Daily', '€', period, multiplier, 1);

% some statistics
disp(['Period: ', num2str(period)])
disp(['Multiplier: ', num2str(multiplier)])
disp(['Number of uptrend periods: ', num2str(sum(direction == 1))])
disp(['Number of downtrend periods: ', num2str(sum(direction == -1))])
disp(['Number of trend changes: ', num2str(sum(diff(direction) ~= 0))])