function [tradesAllOoS, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = myMonteCarloSuperTrendRSIStrategyISOoS( ...
    dataIS, dataOoS, ...
    FTSname, TimeFrame, Currency, ...
    ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
    SLRange, TPRange, ...
    TradeFut, Qumin, ...
    nSim, nFutTrades, plotparam)
%%%%%%%%%%%%%%%%%%%%%%% Help myMonteCarloSuperTrendRSIStrategyISOoS %%%%%%%%%%%%%%%%%%%%%
% The function myMonteCarloSuperTrendRSIStrategyISOoS executes MC simulations 
% on the Equity Curve of the SuperTrend + RSI Strategy
%
% INPUT:
%   dataIS...................In-Sample data matrix [Date, Open, High, Low, Close]
%   dataOoS..................Out-of-Sample data matrix [Date, Open, High, Low, Close]
%   FTSname..................Name of the time series (e.g., 'Deutsche Bank')
%   TimeFrame................Time unit of the data (e.g., 'Daily')
%   Currency.................Currency symbol (e.g., '€')
%   ST_periodRange...........Vector of SuperTrend ATR periods to test
%   ST_multiplierRange.......Vector of SuperTrend multipliers to test
%   RSI_periodRange..........Vector of RSI periods to test
%   RSI_oversold.............RSI oversold threshold (typically 30)
%   RSI_overbought...........RSI overbought threshold (typically 70)
%   SLRange..................Vector of Stop Loss percentages to test
%   TPRange..................Vector of Take Profit percentages to test
%   TradeFut.................Number of future trades on which the decision is based
%   Qumin....................Quantile threshold (e.g., 0.15) for decision
%   nSim.....................Number of Monte Carlo simulations
%   nFutTrades...............Number of future trades to simulate
%   plotparam................1 -> plot, 0 -> no plot
%
% OUTPUT:
%   tradesAllOoS.............Out-of-sample trades (non-zero), possibly truncated
%   ST_periodOpt.............Optimal SuperTrend period from IS data
%   ST_multiplierOpt.........Optimal SuperTrend multiplier from IS data
%   RSI_periodOpt............Optimal RSI period from IS data
%   SLOpt....................Optimal Stop Loss from IS data
%   TPOpt....................Optimal Take Profit from IS data
%
% Example:
%   [tradesOoS, ST_per, ST_mult, RSI_per, SL, TP] = myMonteCarloSuperTrendRSIStrategyISOoS(...
%       dataIS, dataOoS, 'DEUTSCHE BANK', 'Daily', '€', ...
%       [7, 10, 14], [2, 3, 4], [10, 14, 20], 30, 70, [2, 3, 5], [10, 15, 20], ...
%       50, 0.15, 1000, 100, 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[~, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = ...
    mySensitivitySuperTrendRSIStrategy(dataIS, FTSname, TimeFrame, Currency, ...
        ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, ...
        SLRange, TPRange, 0);

[~, ~, tradesAllIS, ~] = my_SuperTrend_RSI_Strategy_SLTP(dataIS, FTSname, TimeFrame, Currency, ...
    ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, RSI_overbought, SLOpt, TPOpt, 0);

% Monte-Carlo Simulations 
tradesAllIS = tradesAllIS(tradesAllIS ~= 0);         
ECclean = cumsum([0; tradesAllIS]);                  
rr = emprand(tradesAllIS, nFutTrades, nSim);         
Traj = ECclean(end) + cumsum([zeros(1, nSim); rr]); % (nFutTrades+1) x nSim
MeanTraj = mean(Traj, 2);
QUminTraj = quantile(Traj', Qumin);
QUmaxTraj = quantile(Traj', 1 - Qumin);

% Statistics
EC_final = Traj(end,:);               
MaxDD = zeros(1, nSim);              
MaxConsecLoss = zeros(1, nSim);       

for sim = 1:nSim
    % Max Drawdown
    ec = Traj(:, sim);
    peak = -Inf; mdd = 0;
    for i = 1:length(ec)
        peak = max(peak, ec(i));
        mdd = max(mdd, peak - ec(i));
    end
    MaxDD(sim) = mdd;
    
    % Max consecutive negative trades
    tradesSim = rr(:, sim);
    streak = 0; maxStreak = 0;
    for t = 1:length(tradesSim)
        if tradesSim(t) < 0
            streak = streak + 1;
            maxStreak = max(maxStreak, streak);
        else
            streak = 0;
        end
    end
    MaxConsecLoss(sim) = maxStreak;
end

% percentiles
pct = [5, 25, 50, 75, 95];
EC_pct = prctile(EC_final, pct);
DD_pct = prctile(MaxDD, pct);
ConsecLoss_pct = prctile(MaxConsecLoss, pct);

% Display
disp('Monte-Carlo Metrics Percentiles (IS-based simulations):');
disp(table(pct', EC_pct', DD_pct', ConsecLoss_pct', ...
    'VariableNames', {'Percentile', 'EC_final', 'MaxDD', 'MaxConsecLoss'}));


% Out-of-Sample Trades & trajectory
[~, ~, tradesAllOoS, ~] = my_SuperTrend_RSI_Strategy_SLTP(dataOoS, FTSname, TimeFrame, Currency, ...
    ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, RSI_overbought, SLOpt, TPOpt, 0);

tradesAllOoS = tradesAllOoS(tradesAllOoS ~= 0);
TrajReal = ECclean(end) + cumsum([0; tradesAllOoS]);  % real OoS starting at ECclean(end)

cond1 = length(TrajReal) >= TradeFut + 1;
if cond1
    cond2 = sum(TrajReal(1:TradeFut + 1) - QUminTraj(1:TradeFut + 1)' < 0) > 0;
    if cond2
        tradesAllOoS = tradesAllOoS(1:TradeFut + 1);
    else
        TradeFut = length(tradesAllOoS) - 1;
    end
end

% plot 
if plotparam
    figure;
    plot(ECclean, 'g', 'LineWidth', 2);
    hold on;
    grid minor;
    startIdx = length(ECclean);
    xSim = startIdx:(startIdx + nFutTrades);
    h1 = plot(xSim, Traj, 'Color', [0.3 0.8 1]);  
    h2 = plot(xSim, MeanTraj, 'b', 'LineWidth', 2.5);
    h3 = plot(xSim, QUminTraj, 'r--', 'LineWidth', 2);
    plot(xSim, QUmaxTraj, 'r--', 'LineWidth', 2);
    
    % plot real OoS trajectory
    if ~isempty(TrajReal)
        plotLength = min(TradeFut + 1, length(TrajReal));
        xReal = startIdx:(startIdx + plotLength - 1);
        h4 = plot(xReal, TrajReal(1:plotLength), 'c', 'LineWidth', 3);
    end
    
    xlabel('Number of Trades');
    ylabel(Currency);
    title([FTSname, ' : EC (IS + OoS) SuperTrend+RSI Strategy with Monte-Carlo Simulations']);
    if ~isempty(TrajReal)
        legend([h1(1), h2, h3, h4], 'Simulated paths', 'Mean', ...
            [num2str(Qumin*100) '% / ' num2str((1-Qumin)*100) '% Quantiles'], ...
            'OoS Real', 'Location', 'best');
    else
        legend([h1(1), h2, h3], 'Simulated paths', 'Mean', ...
            [num2str(Qumin*100) '% / ' num2str(0.75*100) '% Quantiles'], ...
            'Location', 'best');
    end
    
    hold off;
end
end