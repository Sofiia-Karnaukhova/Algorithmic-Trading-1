function ATR = myATR(data, FTSname, TimeFrame, Currency, period, plotparam)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Help myATR %%%%%%%%%%%%%%%%%%%%%%%%%%
% this function calculates the Average True Range (ATR)
%
% Inputs:
% data..........matrix of real data, 5 columns: date(num), open,
%               high, low, closing price
% FTSname.......name of the financial time series (string)
% TimeFrame.....name of the time frame (string) e.g. 'Daily', '5 Min'
% Currency......Currency of the financial time series (used for ylabel)
% period........integer, length of time window 
% plotparam.....boolean (0/1), if == 1 -> plot
%
% Outputs:
% ATR...........Average True Range of the Time Series
%
% Example (example input):
%   ATR = myATR(data, FTSname, 'Daily', '€', 14, 1);
%
% where: (from test_myATR.m)
%   adress = '/Users/sofiakarnauhova/Downloads/';
%   FTSname = 'DEUTSCHE BANK AG NA ON_Daily.mat';
%   data = load([adress, FTSname]);
%   data = data.data;
%   data = data(:,1:5);
%   FTSname = FTSname(1:13);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% preparing the data
high_prices = data(:,3);
low_prices = data(:,4);
close_prices = data(:,5);

% defining the ATR
[s1, ~] = size(data);
TR = zeros(s1,1);
ATR = zeros(s1,1);

% Calculating True Range (TR)
% For the first day, TR = High - Low (no previous close available)
TR(1) = high_prices(1) - low_prices(1);

% Calculating now TR for each subsequent day
for idx = 2:s1
    % Current High less the current Low
    range1 = high_prices(idx) - low_prices(idx);
    
    % Current High less the previous Close (absolute value)
    range2 = abs(high_prices(idx) - close_prices(idx-1));
    
    % Current Low less the previous Close (absolute value)
    range3 = abs(low_prices(idx) - close_prices(idx-1));
    
    % TR(today) = maximum of the three values
    TR(idx) = max([range1, range2, range3]);
end

% Calculating ATR
% Initializing first ATR as the simple average of first N TRs
ATR(period) = mean(TR(1:period));

% Calculating subsequent ATR values 
for idx = (period+1):s1
    ATR(idx) = ((period - 1) * ATR(idx-1) + TR(idx)) / period;
end

% Plot time series with the ATR
if plotparam == 1
    f = figure;
    f.Position = [150 150 2000 950];
    
    % Subplot 1: Price
    ax1 = subplot(2,1,1);
    plot(close_prices(period:s1))
    grid minor
    title([FTSname,' : Closing Price'])
    xlabel(TimeFrame)
    ylabel(Currency)
    
    % Subplot 2: ATR
    ax2 = subplot(2,1,2);
    plot(ATR(period:s1), 'LineWidth', 1.5)
    grid minor
    title(['Average True Range (ATR) of period ', num2str(period)])
    xlabel(TimeFrame)
    ylabel(['ATR (', Currency, ')'])
    legend(['ATR ' num2str(period)], 'Location', 'best')
    linkaxes([ax1, ax2], 'x');
end