% test_myMonteCarloSuperTrendRSIStrategyISOoS.m, @Sofiia Karnaukhova 
% All parameters can be changed and further adjusted
clear, clc, close all

% Path to my data
%adress = eg. :'/Users/sofiakarnauhova/Downloads/';

% All 11 shares used from the DAX 30 for the presentation
%FTSname = 'CONTINENTAL AG ON_Daily.mat';
%FTSname = 'SAP SE ON_Daily.mat';
% FTSname = 'SIEMENS AG  NA ON_Daily.mat';
% FTSname = 'VOLKSWAGEN AG VZO ON_Daily.mat';
% FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
% FTSname = 'ADIDAS AG NA ON_Daily.mat';
% FTSname = 'ALLIANZ SE NA ON_Daily.mat';
% FTSname = 'BASF SE NA ON_Daily.mat';
FTSname = 'BAYER AG NA ON_Daily.mat';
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
n = round(size(data, 1) * 0.90);
% 80/20 split (80% In-Sample, 20% Out-of-Sample)
% n = round(size(data, 1) * 0.80);
% 70/30 split (70% In-Sample, 30% Out-of-Sample)
% n = round(size(data, 1) * 0.70);
% Fixed number of observations
% n = 4000;
dataIS = data(1:n, :);
dataOoS = data(n+1:end, :);
TradeFut = 20;        
Qumin = 0.05;         
nSim = 1000;          
nFutTrades = 180;     

[tradesAllOoS, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = ...
    myMonteCarloSuperTrendRSIStrategyISOoS(dataIS, dataOoS, FTSname, TimeFrame, Currency, ...
    ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
    SLRange, TPRange, TradeFut, Qumin, nSim, nFutTrades, plotparam);

% to display optimal parameters and statistics
fprintf('Data Split: %d observations IS / %d observations OoS\n', n, size(data, 1) - n);
fprintf('\nOptimal Parameters (from IS data):\n');
fprintf('  SuperTrend Period: %d\n', ST_periodOpt);
fprintf('  SuperTrend Multiplier: %.1f\n', ST_multiplierOpt);
fprintf('  RSI Period: %d\n', RSI_periodOpt);
fprintf('  Stop Loss: %.1f%%\n', SLOpt);
fprintf('  Take Profit: %.1f%%\n', TPOpt);
fprintf('\nOut-of-Sample Results:\n');
fprintf('  Total OoS Trades: %d\n', length(tradesAllOoS));
fprintf('  OoS Winning Trades: %d\n', sum(tradesAllOoS > 0));
fprintf('  OoS Win Rate: %.2f%%\n', sum(tradesAllOoS > 0) / length(tradesAllOoS) * 100);
fprintf('  OoS Final P&L: %.2f %s\n', sum(tradesAllOoS), Currency);
fprintf('\nMonte Carlo Settings:\n');
fprintf('  Number of Simulations: %d\n', nSim);
fprintf('  Future Trades Simulated: %d\n', nFutTrades);
fprintf('  Decision Window (TradeFut): %d trades\n', TradeFut);
fprintf('  Quantile Threshold (Qumin): %.2f\n', Qumin);