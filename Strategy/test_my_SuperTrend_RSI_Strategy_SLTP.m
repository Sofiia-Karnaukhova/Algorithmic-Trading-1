% test_my_SuperTrend_RSI_Strategy_SLTP.m, @ Sofiia Karnaukhova
clear; clc; close all;

% Path to data
% adress = '';
FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
% FTSname = 'ADIDAS AG NA ON_Daily.mat';
% FTSname = 'CONTINENTAL AG ON_Daily.mat';
% FTSname = 'SAP SE ON_Daily.mat';
% FTSname = 'SIEMENS AG  NA ON_Daily.mat';
% FTSname = 'VOLKSWAGEN AG VZO ON_Daily.mat';
data = load([adress, FTSname]);
data = data.data;
data = data(:,1:5);

% Extracts just the first word (company abbreviation) and breaks on ' ', so
% I thought might be a good solution to always have the FTSname printed
% correctly, except for DEUTSCHE BANK
if contains(FTSname, 'DEUTSCHE BANK')
    FTSname = FTSname(1:13);
else
    FTSname = strtok(FTSname, ' ');
end

TimeFrame = 'Daily';
Currency = '€';
ST_period = 10;
ST_multiplier = 3;
RSI_period = 14;
RSI_oversold = 30;
RSI_overbought = 70;
SL = 5;
TP = 12;
plotparam = 1;

tic;
[SuperTrend, RSI, tradesAll, EC] = my_SuperTrend_RSI_Strategy_SLTP(data, FTSname, ...
    TimeFrame, Currency, ST_period, ST_multiplier, RSI_period, RSI_oversold, ...
    RSI_overbought, SL, TP, plotparam);
CT = toc;

% statistics
trades = tradesAll(tradesAll ~= 0);
numTrades = sum(tradesAll ~= 0);
winningTrades = sum(tradesAll > 0);
losingTrades = sum(tradesAll < 0);
winRate = (winningTrades / numTrades) * 100;
finalPnL = EC(end);
drawdown = cummax(EC) - EC;
maxDD_magnitude = max(drawdown);

% Maximum Drawdown Duration
inDrawdown = drawdown > 0;
drawdownPeriods = diff([0; inDrawdown; 0]);
starts = find(drawdownPeriods == 1);
ends = find(drawdownPeriods == -1);
if ~isempty(starts)
    maxDD_duration = max(ends - starts);
else
    maxDD_duration = 0;
end

% Ratio: P&L / Max DD
if maxDD_magnitude > 0
    PnL_DD_ratio = finalPnL / maxDD_magnitude;
else
    PnL_DD_ratio = Inf;
end

% Ratio: P&L of Positive Trades / P&L of Negative Trades
if losingTrades > 0
    profitFactor = sum(trades(trades > 0)) / abs(sum(trades(trades < 0)));
else
    profitFactor = Inf;
end

% Additional useful statistics
if winningTrades > 0
    avgWin = mean(trades(trades > 0));
else
    avgWin = 0;
end

if losingTrades > 0
    avgLoss = mean(trades(trades < 0));
else
    avgLoss = 0;
end

% results
fprintf('1. Total P&L: %.2f %s\n', finalPnL, Currency)
fprintf('2. Maximum Drawdown Duration: %d days\n', maxDD_duration)
fprintf('3. Maximum Drawdown Magnitude: %.2f %s\n', maxDD_magnitude, Currency)
fprintf('4. Ratio (P&L / Max DD): %.2f\n', PnL_DD_ratio)
fprintf('5. Ratio (Profit Factor): %.2f\n', profitFactor)
fprintf('Total Trades: %d\n', numTrades)
fprintf('Winning Trades: %d\n', winningTrades)
fprintf('Losing Trades: %d\n', losingTrades)
fprintf('Win Rate: %.2f%%\n', winRate)
fprintf('Average Win: %.2f %s\n', avgWin, Currency)
fprintf('Average Loss: %.2f %s\n', avgLoss, Currency)