function RSI = myRSI(data, FTSname, TimeFrame, Currency, period, OHLC, plotparam)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Help myRSI %%%%%%%%%%%%%%%%%%%%%%%%%%
% this function calculates the Relative Strength Index (RSI)
% using Wilder's Smoothing method
%
% Inputs:
%   data..........matrix of real data, 5 columns: date(num), open,
%                 high, low, closing price
%   FTSname.......name of the financial time series (string)
%   TimeFrame.....name of the time frame (string) e.g. 'Daily', '5 Min'
%   Currency......Currency of the financial time series (used for ylabel)
%   period........integer, length of time window of the RSI (N, typically 14)
%   OHLC..........string: "O" = Open,
%                         "H" = High,
%                         "L" = Low,
%                         "C" = Close;
%   plotparam.....boolean (0/1), if == 1 -> plot
%
% Outputs:
%   RSI...........Relative Strength Index of the Time Series (0-100)
%
% Formula:
%   Average Gain = Sum of gains over period N / N
%   Average Loss = Sum of losses over period N / N
%   RS = Average Gain / Average Loss
%   RSI = 100 - (100 / (1 + RS))
%
%   First average uses simple mean of first N periods
%   Subsequent averages use Wilder's smoothing:
%     avgGain = (prevAvgGain × (N-1) + currentGain) / N
%     avgLoss = (prevAvgLoss × (N-1) + currentLoss) / N
%
% Example (example input):
%   RSI = myRSI(data, FTSname, 'Daily', '€', 14, "C", 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% preparing the data
if OHLC == "O"
   v = data(:,2);
   txt = 'Open Price';
elseif OHLC == "H"
   v = data(:,3);
   txt = 'High Price';
elseif OHLC == "L"
   v = data(:,4);
   txt = 'Low Price';
elseif OHLC == "C"
   v = data(:,5);
   txt = 'Closing Price';
else
   error('Invalid OHLC input. Use "O", "H", "L", or "C".');
end

% defining the RSI
[s1, ~] = size(data);
RSI = zeros(s1, 1);

% calculating price changes (length s1-1)
delta = diff(v);

% separating gains and losses
gains = max(delta, 0);
losses = max(-delta, 0);

% calculating first average gain and loss
% Average Gain = Sum of gains over first N periods / N
avgGain = sum(gains(1:period)) / period;
% Average Loss = Sum of losses over first N periods / N
avgLoss = sum(losses(1:period)) / period;

% calculate first RSI value
if avgLoss == 0
    RSI(period + 1) = 100;
else
    RS = avgGain / avgLoss;
    RSI(period + 1) = 100 - (100 / (1 + RS));
end

% calculating subsequent RSI values using Wilder's smoothing
for idx = (period + 2):s1
    % Wilder's smoothing: avgGain = (prevAvgGain × (N-1) + currentGain) / N
    avgGain = (avgGain * (period - 1) + gains(idx - 1)) / period;
    avgLoss = (avgLoss * (period - 1) + losses(idx - 1)) / period;
    
    % calculate RS and RSI
    if avgLoss == 0
        RSI(idx) = 100;
    else
        RS = avgGain / avgLoss;
        RSI(idx) = 100 - (100 / (1 + RS));
    end
end

% plot 
if plotparam == 1
    f = figure;
    f.Position = [150 150 2000 950];
    
    % subplot 1: price
    ax1 = subplot(2,1,1);
    plot(v(period:s1), 'LineWidth', 1)
    grid minor
    title([FTSname,' : ', txt])
    xlabel(TimeFrame)
    ylabel(Currency)
    
    % subplot 2: RSI
    ax2 = subplot(2,1,2);
    plot(RSI(period:s1), 'b', 'LineWidth', 1.5)
    hold on
    yline(70, 'r--', 'Overbought', 'LineWidth', 1.5)
    yline(30, 'g--', 'Oversold', 'LineWidth', 1.5)
    yline(50, 'k--', 'Neutral', 'LineWidth', 1)
    hold off
    grid minor
    ylim([0 100])
    title(['RSI of period ', num2str(period), ' (Wilder''s Method)'])
    xlabel(TimeFrame)
    ylabel('RSI Value')
    legend(['RSI ' num2str(period)], 'Location', 'best')
    linkaxes([ax1, ax2], 'x');
end