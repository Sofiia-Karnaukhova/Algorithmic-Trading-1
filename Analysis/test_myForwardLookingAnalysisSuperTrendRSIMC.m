clear; clc; close all % Sofiia Karnaukhova

adress = '/Users/sofiakarnauhova/Downloads/';

FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
% FTSname = 'CONTINENTAL AG ON_Daily.mat';
% FTSname = 'SAP SE ON_Daily.mat';
% FTSname = 'SIEMENS AG  NA ON_Daily.mat';
% FTSname = 'VOLKSWAGEN AG VZO ON_Daily.mat';

data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);

% Extracts just the first word (company abbreviation)and breaks on ' ', so
% I thought might be a good solution to always have the FTSname printed
% correctly, except for DEUTSCHE BANK etc

if contains(FTSname, 'DEUTSCHE BANK')
    FTSname = FTSname(1:13);
else
    FTSname = strtok(FTSname, ' ');
end

TimeFrame = 'Daily';
Currency = '€';

ST_periodRange = [7, 10, 14];
ST_multiplierRange = [2, 3, 4];
RSI_periodRange = [10, 14, 20];
RSI_oversold = 30;
RSI_overbought = 70;
SLRange = 1:3;
TPRange = 4:5:25;

length1 = 22;
factorIS = 48;
factorOoS = 40;
MCSim = 1;
Qumin = 0.05;
TradeFut = 10;
nFutTrades = 100;
nSim = 10^3;
plotparam = 1;

[Results, ECOoS] = ForwardLookingAnalysisSuperTrendRSIMC( ...
    data, FTSname, TimeFrame, Currency, ...
    ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
    SLRange, TPRange, ...
    length1, factorIS, factorOoS, MCSim, Qumin, TradeFut, nFutTrades, nSim, plotparam);

