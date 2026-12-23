function [SuperTrend, direction] = mySuperTrend(data, FTSname, TimeFrame, Currency, period, multiplier, plotparam)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Help mySuperTrend %%%%%%%%%%%%%%%%%%%%%%%%%%
% this function calculates the SuperTrend indicator
% Formula I used: https://www.tradingview.com/support/solutions/43000634738-supertrend/
%
% Inputs:
% data..........matrix of real data, 5 columns: date(num), open,
%               high, low, closing price
% FTSname.......name of the financial time series (string)
% TimeFrame.....name of the time frame (string) e.g. 'Daily', '5 Min'
% Currency......Currency of the financial time series (used for ylabel)
% period........integer, length of time window for ATR calculation
% multiplier....real number, multiplier for ATR (typically 2-3)
% plotparam.....boolean (0/1), if == 1 -> plot
%
% Outputs:
% SuperTrend....SuperTrend indicator values
% direction.....1 = uptrend (bullish), -1 = downtrend (bearish)
%
% Example (example input):
%   [SuperTrend, direction] = mySuperTrend(data, FTSname, 'Daily', '€', 10, 3, 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% preparing the data
high_prices = data(:,3);
low_prices = data(:,4);
close_prices = data(:,5);

% defining the SuperTrend variables
[s1, ~] = size(data);
SuperTrend = zeros(s1,1);
direction = zeros(s1,1);

% calculating ATR using myATR function
ATR = myATR(data, FTSname, TimeFrame, Currency, period, 0);

% now calculating Bands
HL2 = (high_prices + low_prices) / 2;
BasicUpperBand = HL2 + multiplier * ATR;
BasicLowerBand = HL2 - multiplier * ATR;

% calculating final bands
FinalUpperBand = zeros(s1,1);
FinalLowerBand = zeros(s1,1);

FinalUpperBand(period) = BasicUpperBand(period);
FinalLowerBand(period) = BasicLowerBand(period);

for idx = (period+1):s1
    if BasicUpperBand(idx) < FinalUpperBand(idx-1) || close_prices(idx-1) > FinalUpperBand(idx-1)
        FinalUpperBand(idx) = BasicUpperBand(idx);
    else
        FinalUpperBand(idx) = FinalUpperBand(idx-1);
    end
    
    if BasicLowerBand(idx) > FinalLowerBand(idx-1) || close_prices(idx-1) < FinalLowerBand(idx-1)
        FinalLowerBand(idx) = BasicLowerBand(idx);
    else
        FinalLowerBand(idx) = FinalLowerBand(idx-1);
    end
end

% determining SuperTrend and Direction
if close_prices(period) <= FinalUpperBand(period)
    SuperTrend(period) = FinalUpperBand(period);
    direction(period) = -1;
else
    SuperTrend(period) = FinalLowerBand(period);
    direction(period) = 1;
end

for idx = (period+1):s1
    if direction(idx-1) == 1
        if close_prices(idx) <= FinalLowerBand(idx)
            direction(idx) = -1;
            SuperTrend(idx) = FinalUpperBand(idx);
        else
            direction(idx) = 1;
            SuperTrend(idx) = FinalLowerBand(idx);
        end
    else
        if close_prices(idx) >= FinalUpperBand(idx)
            direction(idx) = 1;
            SuperTrend(idx) = FinalLowerBand(idx);
        else
            direction(idx) = -1;
            SuperTrend(idx) = FinalUpperBand(idx);
        end
    end
end

% Plot 
if plotparam == 1
    f = figure;
    f.Position = [150 150 2000 600];
    plot(close_prices(period:s1), 'k', 'LineWidth', 1)
    hold on
    
    % separating uptrend and downtrend for coloring
    uptrendST = SuperTrend(period:s1);
    downtrendST = SuperTrend(period:s1);
    uptrendST(direction(period:s1) == -1) = NaN;
    downtrendST(direction(period:s1) == 1) = NaN;
    plot(uptrendST, 'g', 'LineWidth', 2)
    plot(downtrendST, 'r', 'LineWidth', 2)
    hold off
    grid minor
    title([FTSname,' : Closing Price with SuperTrend (Period = ', num2str(period), ', Multiplier = ', num2str(multiplier), ')'])
    xlabel(TimeFrame)
    ylabel(Currency)
    legend('Close Price', 'Uptrend (Buy)', 'Downtrend (Sell)', 'Location', 'best')
end