function [SuperTrend, RSI, tradesAll, EC] = my_SuperTrend_RSI_Strategy_SLTP(data, FTSname, TimeFrame, Currency, periodST, multiplier, periodRSI, RSI_oversold, RSI_overbought, SL, TP, plotparam)
%%%%%%%%%%%%%%%%%%%%%%%%%%          Help          %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% the function my_SuperTrend_RSI_Strategy_SLTP calculates the Equity Curve 
% for the SuperTrend + RSI Strategy 
%
% Inputs:
%   data..................Matrix, m*n :
%                         Dates         == data(:,1)
%                         Open Price    == data(:,2)
%                         High Price    == data(:,3)            
%                         Low  Price    == data(:,4)           
%                         Closing Price == data(:,5)
%   FTSname...............Name of the Timeseries, i.e.: ADIDAS, Amazon,...
%   TimeFrame.............String, frequency of the data, i.e.: Minute, Hour, Days...
%   Currency..............String or Symbol for the currency of the prices
%   periodST..............Positive integer, ATR period for SuperTrend (eg 10-14)
%   multiplier............Positive real, SuperTrend multiplier (eg 2-3)
%   periodRSI.............Positive integer, RSI period (eg 14)
%   RSI_oversold..........RSI oversold level (eg 30)
%   RSI_overbought........RSI overbought level (eg 70)
%   SL....................Positive real, Stop Loss in percentage
%   TP....................Positive real, Take Profit in percentage
%   plotparam.............if 1 -> TS, indicators, and EC are plotted
%
% Outputs:
%   SuperTrend............SuperTrend indicator values
%   RSI...................RSI indicator values
%   tradesAll.............P&L of all Trades 
%   EC....................Equity Curve
%
% Example:
%   [ST, RSI, tradesAll, EC] = my_SuperTrend_RSI_Strategy_SLTP(data, 'DEUTSCHE BANK', ...
%       'Daily', '€', 10, 3, 14, 30, 70, 3, 12, 1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% calculating SuperTrend and RSI, define Open, Close, SL and TP
[SuperTrend, direction] = mySuperTrend(data, FTSname, TimeFrame, Currency, periodST, multiplier, 0);
RSI = myRSI(data, FTSname, TimeFrame, Currency, periodRSI, "C", 0);

% first valid index for each indicator
firstValidST = periodST;
firstValidRSI = periodRSI + 1;  % RSI needs period+1 because of diff() 

% remove initial periods where indicators are not ready
maxWarmup = max(firstValidST, firstValidRSI);

SuperTrend(1:maxWarmup - 1) = [];
direction(1:maxWarmup - 1) = [];
RSI(1:maxWarmup - 1) = [];
data(1:maxWarmup - 1, :) = [];

O = data(:,2);
C = data(:,5);
SL = SL/100;
TP = TP/100;

% position vector
position = zeros(length(SuperTrend), 1);

for i = 1:length(SuperTrend)
    if direction(i) == 1 && RSI(i) < RSI_overbought
        position(i) = 1;  % Long position (bullish)
    elseif direction(i) == -1 && RSI(i) > RSI_oversold
        position(i) = -1; % Short position (bearish)
    else
        position(i) = 0;  % Flat (stop trading)
    end
end

% P&L of each trade
tradesAll = zeros(length(position), 1);
tradeOpen = O(1); % Open Price of 1st Trade
tradeInd = 1; % index for Loop

% check if the last positions are the same
if position(end-1) == position(end)
    l1 = length(position);
else
    jj = length(position);
    while jj > 1 && position(jj) ~= position(jj - 1)
        jj = jj - 1;
    end
    l1 = jj;
end

% loop and calculate the P&L of each Trade
for ii = 2:l1
    % exit LONG position (was long, now not long)
    if position(ii-1) == 1 && position(ii) ~= 1
        dataTrade = data(tradeInd:ii,:);
        Trade = 0;
        index = 1;
        LT = size(dataTrade,1);
        tradeSL = tradeOpen*(1 - SL);
        tradeTP = tradeOpen*(1 + TP);
        while index <= LT
            % define Open, High and Low of the Period
            tmpOpen = dataTrade(index,2);
            tmpHigh = dataTrade(index,3);
            tmpLow = dataTrade(index,4);
            % Open <= StopLoss
            if tmpOpen <= tradeSL
               Trade = tmpOpen - tradeOpen;
               break
            % Open >= Take Profit
            elseif tmpOpen >= tradeTP
                Trade = tmpOpen - tradeOpen;
                break
            % Open is OK, tmpLow > SL, tmpHigh >= TP
            elseif and(tmpLow > tradeSL, tmpHigh >= tradeTP)
                Trade = tradeOpen*TP;
                break
            % Open is OK, tmpLow <= SL, tmpHigh < TP
            elseif and(tmpLow <= tradeSL, tmpHigh < tradeTP)
                Trade = -tradeOpen*SL;
                break
            % Open is OK, tmpLow <= SL, tmpHigh >= TP    
            elseif and(tmpLow <= tradeSL, tmpHigh >= tradeTP)
                Trade = -tradeOpen*SL;   
                break
            elseif and(Trade == 0, index == LT)
                Trade = O(ii + 1) - tradeOpen;
                break
            end
            index = index + 1;
        end
        if ii < l1
            tradeOpen = O(ii+1);
            tradeInd = ii + 1;
        end
        
    elseif position(ii-1) == -1 && position(ii) ~= -1
        % Last Trade was Short
        dataTrade = data(tradeInd : ii, 2 : 5);
        Trade = 0;
        index = 1;
        LT = size(dataTrade,1);
        tradeTP = tradeOpen*(1 - TP);
        tradeSL = tradeOpen*(1 + SL);        
        while index <= LT
            % define Open, High and Low of the Period
            tmpOpen = dataTrade(index, 1);
            tmpHigh = dataTrade(index, 2);
            tmpLow = dataTrade(index, 3);
            % Open > StopLoss
            if tmpOpen >= tradeSL 
                Trade = tradeOpen - tmpOpen;
                break     
            % Open < TakeProfit
            elseif tmpOpen <= tradeTP 
                Trade = tradeOpen - tmpOpen;
                break            
            % Open ok, but price trigger in the same Day SL and TP
            elseif and(tmpLow <= tradeTP, tmpHigh >= tradeSL)
                Trade = -SL*tradeOpen;
                break            
            % Open is ok, Price trigger the Takeprofit and High lower than SL
            elseif and(tmpLow <= tradeTP, tmpHigh < tradeSL)
                Trade = TP*tradeOpen;
                break          
            % Open is ok, Price trigger the StopLoss and Low Higher than TP
            elseif and(tmpHigh >= tradeSL, tmpLow > tradeTP)
                Trade = -SL*tradeOpen;
                break        
            % Nothing happened, P&L of actual Trade calculated with next Open
            elseif and(index == LT, Trade == 0)
                Trade = tradeOpen - O(ii+1);
            end
            index = index + 1;
        end
        if ii < length(position)
            tradeOpen = O(ii + 1);
            tradeInd = ii + 1;
        end
        
    else
        Trade = 0;
    end
    
    % enter new position (from flat to long/short)
    if position(ii) ~= 0 && position(ii-1) == 0
        if ii < l1
            tradeOpen = O(ii + 1);
            tradeInd = ii + 1;
        end
    end
    
    if ii < length(position)
        tradesAll(ii + 1) = Trade;
    end
end

% calculate Equity Curve
EC = cumsum(tradesAll);

% plot
if plotparam == 1
   f = figure;
   f.Position = [150 150 2000 1100];
   
   % subplot 1: price with SuperTrend
   ax1 = subplot(3,1,1);
   
   % separate uptrend and downtrend
   uptrendST = SuperTrend;
   downtrendST = SuperTrend;
   uptrendST(direction == -1) = NaN;
   downtrendST(direction == 1) = NaN;
   
   plot(C, 'b')
   hold on
   plot(uptrendST, 'g', 'LineWidth', 1)
   plot(downtrendST, 'r', 'LineWidth', 1)
   hold off
   title([FTSname, ' : Closing Price with SuperTrend (Period=', num2str(periodST), ', Multiplier=', num2str(multiplier), ')'])
   xlabel(TimeFrame)
   ylabel(Currency)
   legend('Close', 'Uptrend', 'Downtrend', 'Location', 'best')
   grid minor
   
   % subplot 2: RSI
   ax2 = subplot(3,1,2);
   plot(RSI, 'b', 'LineWidth', 1.5)
   hold on
   yline(RSI_overbought, 'r--', 'LineWidth', 1.5)
   yline(RSI_oversold, 'g--', 'LineWidth', 1.5)
   yline(50, 'k--', 'LineWidth', 1)
   hold off
   title(['RSI (Period = ', num2str(periodRSI), ')'])
   xlabel(TimeFrame)
   ylabel('RSI')
   ylim([0 100])
   grid minor
   
   % subplot 3: equity curve
   ax3 = subplot(3,1,3);
   plot(EC, 'g', 'LineWidth', 1.5)
   title([FTSname, ' : Equity Curve with SuperTrend+RSI Strategy, SL = ', ...
          num2str(SL*100),'%, TP = ', num2str(TP*100),'%'])
   xlabel(TimeFrame)
   ylabel(Currency)
   grid minor
   
   linkaxes([ax1, ax2, ax3], 'x')
end