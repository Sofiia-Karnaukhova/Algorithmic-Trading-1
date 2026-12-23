% test_my_IS_OoS_SuperTrendRSIStrategy_SLTP.m, @ Sofiia Karnaukhova
% All parameters can be changed and further adjusted
clear, clc, close all

% Path to data
% adress = '';

% All 11 shares used from the DAX 30 
% FTSname = 'CONTINENTAL AG ON_Daily.mat';
% FTSname = 'SAP SE ON_Daily.mat';
% FTSname = 'SIEMENS AG  NA ON_Daily.mat';
% FTSname = 'VOLKSWAGEN AG VZO ON_Daily.mat';
FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
% FTSname = 'ADIDAS AG NA ON_Daily.mat';
% FTSname = 'ALLIANZ SE NA ON_Daily.mat';
% FTSname = 'BASF SE NA ON_Daily.mat';
% FTSname = 'BAYER AG NA ON_Daily.mat';
% FTSname = 'BAYMOTOREN WERKE AG ST_Daily.mat';
% FTSname = 'BEIERSDORF AG ON_Daily.mat';

data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);

% Extracts just the first word (company abbreviation) and breaks on ' ', so
% I thought might be a good solution to always have the FTSname printed
% correctly, except for DEUTSCHE BANK etc
if contains(FTSname, 'DEUTSCHE BANK')
    FTSname = FTSname(1:13);
elseif contains(FTSname, 'BAYMOTOREN WERKE')
    FTSname = FTSname(1:22);
else
    FTSname = strtok(FTSname, ' ');
end

TimeFrame = 'Daily';
Currency = '€';
plotparam = 1;

% Parameter ranges for sensitivity analysis
ST_periodRange = [7, 10, 14];
ST_multiplierRange = [2, 3, 4];
RSI_periodRange = [10, 14, 20];
RSI_oversold = 30;
RSI_overbought = 70;
SLRange = 2:1:5;
TPRange = 10:5:25;

% 90/10 split (90% In-Sample, 10% Out-of-Sample)
% n = round(size(data, 1) * 0.90);
% 80/20 split (80% In-Sample, 20% Out-of-Sample)
% n = round(size(data, 1) * 0.80);
% 70/30 split (70% In-Sample, 30% Out-of-Sample)
% n = round(size(data, 1) * 0.70);
% Fixed number of observations
n = 4000;

[EC_IS, EC_OoS] = my_IS_OoS_SuperTrendRSIStrategy_SLTP(data, FTSname, TimeFrame, ...
    Currency, ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, ...
    RSI_overbought, SLRange, TPRange, n, plotparam);

fprintf('Data Split: %d observations IS / %d observations OoS\n', n, size(data, 1) - n);
fprintf('IS Final P&L: %.2f %s\n', EC_IS(end), Currency);
fprintf('OoS Final P&L: %.2f %s\n', EC_OoS(end), Currency);
fprintf('Performance Ratio (OoS/IS): %.2f%%\n', (EC_OoS(end) / EC_IS(end)) * 100);
IS_maxDD = min(EC_IS - cummax(EC_IS));
OoS_maxDD = min(EC_OoS - cummax(EC_OoS));
fprintf('IS Max Drawdown: %.2f %s\n', IS_maxDD, Currency);
fprintf('OoS Max Drawdown: %.2f %s\n', OoS_maxDD, Currency);