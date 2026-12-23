function [ECall, ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, SLOpt, TPOpt] = mySensitivitySuperTrendRSIStrategy(data, FTSname, TimeFrame, Currency, ST_periodRange, ST_multiplierRange, RSI_periodRange, RSI_oversold, RSI_overbought, SLRange, TPRange, plotparam)

%%%%%%%%%        Help mySensitivitySuperTrendRSIStrategy %%%%%%%%%%%%%%%%%%%%%%%%%%%
% the function mySensitivitySuperTrendRSIStrategy performs a sensitivity analysis 
% for the SuperTrend + RSI trading strategy by testing all combinations of 
% SuperTrend periods, SuperTrend multipliers, RSI periods, Stop Loss (SL) and 
% Take Profit (TP) parameters to find the optimal parameters that maximizes 
% the Equity Curve (EC).
%
% Inputs:
% data...................Matrix, m*n:
%                        Dates         == data(:,1)
%                        Open Price    == data(:,2)
%                        High Price    == data(:,3)
%                        Low  Price    == data(:,4)
%                        Closing Price == data(:,5)
% FTSname................name of the Time Series
% TimeFrame..............string, frequency of the data
% Currency...............string or symbol for the currency
% ST_periodRange.........vector of positive integers, SuperTrend ATR periods to test
% ST_multiplierRange.....vector of positive real numbers, SuperTrend multipliers to test
% RSI_periodRange........vector of positive integers, RSI periods to test
% RSI_oversold...........RSI oversold threshold (typically 30)
% RSI_overbought.........RSI overbought threshold (typically 70)
% SLRange................vector of positive real numbers, Stop Loss values in percentage
% TPRange................vector of positive real numbers, Take Profit values in percentage
% plotparam..............If 1 -> plots for optimal parameters
%
% Outputs:
% ECall..................5D Matrix containing EC final values for each combination:
%                        ECall(i,j,k,l,m) corresponds to:
%                        ST_period = ST_periodRange(i)
%                        ST_multiplier = ST_multiplierRange(j)
%                        RSI_period = RSI_periodRange(k)
%                        SL = SLRange(l)
%                        TP = TPRange(m)
% ST_periodOpt...........Optimal SuperTrend period
% ST_multiplierOpt.......Optimal SuperTrend multiplier
% RSI_periodOpt..........Optimal RSI period
% SLOpt..................Optimal Stop Loss percentage
% TPOpt..................Optimal Take Profit percentage
%
% Example:
% [ECall, ST_per, ST_mult, RSI_per, SL, TP] = ...
%     mySensitivitySuperTrendRSIStrategy(data, 'DEUTSCHE BANK', 'Daily', '€', ...
%     [7, 10, 14], [2, 3, 4], [10, 14, 20], 30, 70, [2, 3, 5], [8, 12, 15], 1);
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Calculate the EC for all possible combinations of the parameters
ECall = zeros(length(ST_periodRange), length(ST_multiplierRange), ...
              length(RSI_periodRange), length(SLRange), length(TPRange));

for ii = 1:length(ST_periodRange)
    for jj = 1:length(ST_multiplierRange)
        for kk = 1:length(RSI_periodRange)
            for ll = 1:length(SLRange)
                for mm = 1:length(TPRange)
                    [~, ~, ~, EC] = my_SuperTrend_RSI_Strategy_SLTP(data, FTSname, TimeFrame, ...
                        Currency, ST_periodRange(ii), ST_multiplierRange(jj), ...
                        RSI_periodRange(kk), RSI_oversold, RSI_overbought, ...
                        SLRange(ll), TPRange(mm), 0);
                     
                    ECall(ii, jj, kk, ll, mm) = EC(end);
                    
                end
            end
        end
    end
    disp(['Done with SuperTrend period = ', num2str(ST_periodRange(ii))])
end

% Search for Optimal Parameters
[~, linearIndex] = max(ECall(:));
[ii, jj, kk, ll, mm] = ind2sub(size(ECall), linearIndex);

ST_periodOpt = ST_periodRange(ii);
ST_multiplierOpt = ST_multiplierRange(jj);
RSI_periodOpt = RSI_periodRange(kk);
SLOpt = SLRange(ll);
TPOpt = TPRange(mm);

% Run strategy with optimal parameters to get full outputs
[SuperTrendOpt, RSIOpt, ~, ECopt] = my_SuperTrend_RSI_Strategy_SLTP(data, FTSname, TimeFrame, Currency, ...
    ST_periodOpt, ST_multiplierOpt, RSI_periodOpt, RSI_oversold, RSI_overbought, ...
    SLOpt, TPOpt, 0);

% Plot
if plotparam == 1
    f = figure;
    f.Position = [200 100 1800 1200];
    % max period for data alignment
    maxPeriod = max(ST_periodOpt, RSI_periodOpt + 1);
    
    % Price with SuperTrend
    ax1 = subplot(3, 1, 1);
    plot(data(maxPeriod:end, 5), 'b', 'LineWidth', 1.2)
    hold on
    plot(SuperTrendOpt, 'r--', 'LineWidth', 1.5)
    hold off
    grid minor
    xlabel(TimeFrame)
    ylabel(Currency)
    title([FTSname, ' : Closing Price with Optimal SuperTrend (Period=', ...
        num2str(ST_periodOpt), ', Multiplier=', num2str(ST_multiplierOpt), ')'])
    legend('Close Price', 'SuperTrend', 'Location', 'best')
    
    % RSI
    ax2 = subplot(3, 1, 2);
    plot(RSIOpt, 'k', 'LineWidth', 1.5)
    hold on
    yline(RSI_overbought, 'r--', 'Overbought', 'LineWidth', 1.5)
    yline(RSI_oversold, 'g--', 'Oversold', 'LineWidth', 1.5)
    yline(50, 'b:', 'Neutral', 'LineWidth', 1)
    hold off
    ylim([0 100])
    grid minor
    xlabel(TimeFrame)
    ylabel('RSI Value')
    title(['Optimal RSI (Period=', num2str(RSI_periodOpt), ')'])
    
    % Equity Curve
    ax3 = subplot(3, 1, 3);
    plot(ECopt, 'g', 'LineWidth', 2)
    grid minor
    xlabel(TimeFrame)
    ylabel(Currency)
    title(['Optimal EC with parameters: ST Period=', num2str(ST_periodOpt), ...
        ', ST Mult=', num2str(ST_multiplierOpt), ', RSI Period=', num2str(RSI_periodOpt), ...
        ', SL=', num2str(SLOpt), '%, TP=', num2str(TPOpt), '%'])
    
    linkaxes([ax1, ax2, ax3], 'x')
end

end