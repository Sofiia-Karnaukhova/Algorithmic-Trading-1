function [Results, ECOoS] = ForwardLookingAnalysisSuperTrendRSIMC(data, FTSname, TimeFrame, Currency, ...
    ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, SLRange, TPRange, ...
    length1, factorIS, factorOoS, MCSim, Qumin, TradeFut, nFutTrades, nSim, plotparam)

%%%%%%%%%%%%%%%%%%%%%%%%% Help ForwardLookingAnalysisSuperTrendRSIMC %%%%%%%%%%%%%%%%%%%%%%%%%
%
% Performs a Forward-Looking Analysis (FLA) of a SuperTrend + RSI trading strategy.
%
% INPUTS:
% data              - Matrix (m x n): [Date, Open, High, Low, Close]
% FTSname           - String: Name of the financial time series (e.g., 'DEUTSCHE BANK')
% TimeFrame         - String: Timeframe of the data (e.g., 'Daily')
% Currency          - String: Currency symbol (e.g., '€')
% ST_periodRange    - Vector: Range of SuperTrend ATR periods to test
% ST_multiplierRange- Vector: Range of SuperTrend multipliers to test
% RSI_periodRange   - Vector: Range of RSI periods to test
% RSI_oversold      - Scalar: RSI oversold threshold (typically 30)
% RSI_overbought    - Scalar: RSI overbought threshold (typically 70)
% SLRange           - Vector: Range of Stop-Loss percentages to test
% TPRange           - Vector: Range of Take-Profit percentages to test
% length1           - Scalar: Base window size in days
% factorIS          - Scalar: Multiplier for In-Sample (IS) window size
% factorOoS         - Scalar: Multiplier for Out-of-Sample (OoS) window size
% MCSim             - Scalar: If == 1, MC simulation will be done in each OoS Window
% Qumin             - Scalar: If ECOoS < Qumin after TradeFut -> stop trading in this OoS Window
% TradeFut          - Scalar: After this number of trades, check if ECOoS < Qumin
% nFutTrades        - Scalar: Number of future trades to simulate per trajectory
% nSim              - Scalar: Number of Monte Carlo simulations
% plotparam         - Scalar: If 1, plot the final Out-of-Sample Equity Curve
%
% OUTPUTS:
% Results           - Table with IS/OoS indices, optimal parameters, OoS trade results
% ECOoS             - Full concatenated Out-of-Sample equity curve
%
% Example:
% [Results, ECOoS] = ForwardLookingAnalysisSuperTrendRSIMC(data, 'DEUTSCHE BANK', ...
%     'Daily', '€', [7, 10, 14], [2, 3, 4], [10, 14, 20], 30, 70, 2:5, 10:25, ...
%     22, 48, 12, 1, 0.15, 10, 100, 1000, 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

rng(randi(10^4));

% Calculate window sizes
lengthIS = length1 * factorIS;
lengthOoS = length1 * factorOoS;
lengthAll = lengthIS + lengthOoS;
lengthOfData = size(data, 1);

% Determine number of windows
k = 1;
while lengthAll < lengthOfData
    lengthAll = lengthAll + lengthOoS;
    k = k + 1;
end

% Construct indices for IS and OoS data ranges
ind = zeros(k, 4);
ind(1, :) = [1, lengthIS, lengthIS + 1, lengthIS + lengthOoS];
i = 1;
while i < k
    ind(i + 1, :) = ind(i, :) + lengthOoS;
    i = i + 1;
end
ind(end, end) = lengthOfData;

% Check if last window is too small - if so, merge with previous
maxPeriod = max([max(ST_periodRange), max(RSI_periodRange)]);
if size(ind, 1) >= 2 && ind(end, end) - ind(end-1, end) <= maxPeriod
    aa = ind(end, end);
    ind(end, :) = [];
    ind(end, end) = aa;
end

Results = cell(size(ind, 1), 6);
for hh = 1:size(ind, 1)
    dataIS = data(ind(hh, 1):ind(hh, 2), :);
    dataOoS = data(ind(hh, 3):ind(hh, 4), :);
    
    % Monte Carlo
    if MCSim == 1
        [tradesOoS, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = ...
            myMonteCarloSuperTrendRSIStrategyISOoS(...
                dataIS, dataOoS, ...
                FTSname, TimeFrame, Currency, ...
                ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
                SLRange, TPRange, ...
                TradeFut, Qumin, ...
                nSim, nFutTrades, 1);
    else
        % Search optimal parameters in IS data
        [~, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = ...
            mySensitivitySuperTrendRSIStrategy(dataIS, FTSname, TimeFrame, Currency, ...
                ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
                SLRange, TPRange, 0);
        
        % Apply optimal parameters to OoS data
        [~, ~, tradesOoS, ~] = my_SuperTrend_RSI_Strategy_SLTP(...
            dataOoS, FTSname, TimeFrame, Currency, ...
            ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, RSI_overbought, ...
            SLOpt, TPOpt, 0);
        
        tradesOoS = tradesOoS(tradesOoS ~= 0);
    end
    
    % Save optimized parameters and OoS trades
    Results{hh, 1} = ST_periodOpt;
    Results{hh, 2} = ST_multiplierOpt;
    Results{hh, 3} = RSI_periodOpt;
    Results{hh, 4} = SLOpt;
    Results{hh, 5} = TPOpt;
    Results{hh, 6} = tradesOoS;
    
    disp(['Window OoS number ', num2str(hh), ' done!'])
end

% Build complete OoS equity curve
lengthResults = zeros(size(Results, 1), 1);
for i = 1:size(Results, 1)
    lengthResults(i) = length(Results{i, 6});
end

indices = zeros(size(Results, 1), 2);
indices(1, 1) = 1;
indices(1, 2) = lengthResults(1);
TradesOoS(1:lengthResults(1)) = Results{1, 6};

i = 2;
while i <= size(Results, 1)
    indices(i, 1) = indices(i-1, 2) + 1;
    indices(i, 2) = indices(i, 1) + lengthResults(i) - 1;
    TradesOoS(indices(i, 1):indices(i, 2)) = Results{i, 6};
    i = i + 1;
end

ECOoS = cumsum([0; TradesOoS']);

% Convert Results to table
Results = cell2table(Results, 'VariableNames', ...
    {'ST_Period', 'ST_Multiplier', 'RSI_Period', 'StopLoss_%', 'TakeProfit_%', 'TradesP&L'});

StartIS = table(ind(:, 1), 'VariableNames', {'StartIS'});
EndIS = table(ind(:, 2), 'VariableNames', {'EndIS'});
StartOoS = table(ind(:, 3), 'VariableNames', {'StartOoS'});
EndOoS = table(ind(:, 4), 'VariableNames', {'EndOoS'});
Results = [StartIS, EndIS, StartOoS, EndOoS, Results];

% Plot
if plotparam == 1
    C = data(:, 5);
    f = figure;
    f.Position = [200 100 1400 800];
    subplot(1, 2, 1)
    plot(C(ind(1, 3):end) - C(ind(1, 3)), 'b', 'LineWidth', 1.5)
    xlabel(TimeFrame)
    ylabel(Currency)
    title([FTSname, ' : Buy and Hold'])
    grid minor
    subplot(1, 2, 2)
    plot(ECOoS, 'g', 'LineWidth', 1.5)
    hold on
    yline(0, '--r', 'LineWidth', 1)
    hold off
    xlabel('Number of Trades')
    ylabel(Currency)
    if MCSim == 1
        title(['FLA of SuperTrend+RSI Strategy : Equity Curve (with MC, Qumin = ', num2str(Qumin), ')'])
    else
        title('FLA of SuperTrend+RSI Strategy : Equity Curve')
    end
    grid minor
end

end