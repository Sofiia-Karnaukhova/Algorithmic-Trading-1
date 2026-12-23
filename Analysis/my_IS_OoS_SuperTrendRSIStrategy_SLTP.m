function [EC_IS, EC_OoS] = my_IS_OoS_SuperTrendRSIStrategy_SLTP(data, FTSname, TimeFrame, Currency, ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, SLRange, TPRange, n, plotparam)

%%%%%%%%%%%%%%%%%%%%%%% Help on my_IS_OoS_SuperTrendRSIStrategy_SLTP %%%%%%%%%%%%%%
% the function my_IS_OoS_SuperTrendRSIStrategy_SLTP.m calculates the optimal 
% values of SuperTrend period, SuperTrend multiplier, RSI period, Stop Loss, 
% and Take Profit resulting from the application of the SuperTrend + RSI Strategy 
% on the In Sample Data and tests it on Out of Sample Data
%
% Inputs:
% data..................matrix of real data, 5 columns: date(num), open,
%                       high, low, closing price
% FTSname...............name of the financial time series (string)
% TimeFrame.............name of the time frame (string), e.g., 'Daily', '5 Min'
% Currency..............currency of the financial time series (used for ylabel)
% ST_periodRange........vector of SuperTrend ATR periods to test
% ST_multiplierRange....vector of SuperTrend multipliers to test
% RSI_periodRange.......vector of RSI periods to test
% RSI_oversold..........RSI oversold threshold (eg 30)
% RSI_overbought........RSI overbought threshold (eg 70)
% SLRange...............vector of Stop Loss percentages to test
% TPRange...............vector of Take Profit percentages to test
% n.....................integer, number of observations to use for In-Sample (IS) data
% plotparam.............boolean (0/1), if 1 -> plots the IS and OoS equity curves
%
% Outputs:
% EC_IS.................equity curve from applying the SuperTrend + RSI Strategy 
%                       with optimal parameters on In-Sample data
% EC_OoS................equity curve from applying the SuperTrend + RSI Strategy 
%                       with the same optimal parameters on Out-of-Sample data
%
% Example:
% [EC_IS, EC_OoS] = my_IS_OoS_SuperTrendRSIStrategy_SLTP(data, 'DEUTSCHE BANK', ...
%     'Daily', '€', [7, 10, 14], [2, 3, 4], [10, 14, 20], 30, 70, 2:5, 10:5:25, 500, 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Prepare data IS and OoS
dataIS = data(1:n, :);
dataOoS = data(n+1:end, :);

% Calculate the optimal parameters for IS Data
[~, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = ...
    mySensitivitySuperTrendRSIStrategy(dataIS, FTSname, TimeFrame, Currency, ...
    ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, ...
    RSI_overbought, SLRange, TPRange, 0);

% Calculate the optimal EC for IS Data
[~, ~, ~, EC_IS] = my_SuperTrend_RSI_Strategy_SLTP(dataIS, FTSname, TimeFrame, ...
    Currency, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, ...
    RSI_overbought, SLOpt, TPOpt, 0);

% Calculate the optimal EC for OoS Data
[~, ~, ~, EC_OoS] = my_SuperTrend_RSI_Strategy_SLTP(dataOoS, FTSname, TimeFrame, ...
    Currency, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, ...
    RSI_overbought, SLOpt, TPOpt, 0);

% Plot EC_IS and EC_OoS
if plotparam == 1
    f = figure;
    f.Position = [200 100 2000 900];
    
    subplot(1, 2, 1)
    plot(EC_IS, 'g', 'LineWidth', 1.5)
    grid minor
    xlabel(TimeFrame)
    ylabel(Currency)
    title([FTSname, ' IS Data : Equity Curve with SuperTrend+RSI Strategy, ST period=', ...
        num2str(ST_periodOpt), ', ST mult=', num2str(ST_multiplierOpt), ', RSI period=', ...
        num2str(RSI_periodOpt), ', SL=', num2str(SLOpt), '%, TP=', num2str(TPOpt), '%'])
    
    subplot(1, 2, 2)
    plot(EC_OoS, 'g', 'LineWidth', 1.5)
    grid minor
    xlabel(TimeFrame)
    ylabel(Currency)
    title([FTSname, ' OoS Data : Equity Curve with SuperTrend+RSI Strategy, ST period=', ...
        num2str(ST_periodOpt), ', ST mult=', num2str(ST_multiplierOpt), ', RSI period=', ...
        num2str(RSI_periodOpt), ', SL=', num2str(SLOpt), '%, TP=', num2str(TPOpt), '%'])
end

end