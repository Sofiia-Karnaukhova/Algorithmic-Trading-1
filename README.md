# SuperTrend + RSI Strategy (MATLAB)
## Author
Sofiia Karnaukhova (h12322614) LinkedIn: www.linkedin.com/in/sofiia-karnaukhova, Vienna University of Economics and Business

A rule-based long/short trading strategy that combines a volatility-adaptive trend filter (**SuperTrend**, ATR-based) with a momentum filter (**RSI**), plus stop-loss / take-profit exits. The repo contains the full research pipeline around it: parameter sensitivity analysis, in-sample vs. out-of-sample testing with several split schemes, and a forward-looking analysis with Monte Carlo simulation of trade sequences.

Built for the university course *0671 Algorithmic Trading 1* (WU Vienna, Winter Semester 2025), individual project. Tested on daily data of DAX (daily, weekly). [https://bach.wu.ac.at/d/mvvz/course/671/25W/]

> **Scope note.** This is a research / educational project, just for studying. Results are in euros per one unit of the stock, are shown without transaction costs unless stated, and should be read together with the [Limitations](#limitations) section.
>
> Project was further enlarged in 6259 Algorithmic Trading II (https://bach.wu.ac.at/d/mvvz/course/6259/26S/) with ML (Random Forest) routing for choice of optimal regime (Uptrend/Downtrend/Sideways) and, based on identified regime, application of appropriate trading algorithm. Further work also includes addition of 50/50 weighted choice between regime results of RF and Gradient Boosted Trees (GBT) for trade-off between accuracy/precision.

---

## Strategy

### Indicators
- **SuperTrend** (`ST_period`, `ST_multiplier`): ATR-based upper/lower bands that flip between uptrend and downtrend. It adapts to volatility, but lags and whipsaws in choppy markets.
- **RSI** (`RSI_period`, Wilder smoothing): used as an entry filter, not as a standalone signal.

### Trading rules (three-state position)
| State | Condition | Action |
|---|---|---|
| **Long** (`+1`) | SuperTrend = uptrend **and** RSI < 70 | Buy at next open |
| **Short** (`-1`) | SuperTrend = downtrend **and** RSI > 30 | Sell at next open |
| **Flat** (`0`) | Signals conflict (e.g. uptrend but RSI > 70) | No position, wait for alignment |

Every position also has a **stop-loss (SL, %)** and **take-profit (TP, %)**. Signals are computed on bar *t* and executed at the open of bar *t+1* to avoid lookahead.

**Design rationale:** SuperTrend gives direction but not timing; RSI avoids entering after an exhausted move. Two indicators were chosen to keep the number of parameters manageable and limit overfitting risk.

---

## Methodology

### 1. Sensitivity analysis (grid search)
Full grid over:

| Parameter | Values |
|---|---|
| SuperTrend period | 7, 10, 14 |
| SuperTrend multiplier | 2, 3, 4 |
| RSI period | 10, 14, 20 |
| RSI oversold / overbought | 30 / 70 (fixed) |
| Stop-loss (%) | 2, 3, 4, 5 |
| Take-profit (%) | 10, 15, 20, 25 |

That is **432 configurations per stock**. Each is scored on total P&L, max drawdown (magnitude and duration), P&L / max-DD ratio, profit factor, win rate, and average win/loss.

### 2. In-sample / out-of-sample analysis
Parameters are optimised on the in-sample part only and then frozen for the out-of-sample (OoS) part. Four split schemes are compared: 90/10, 80/20, 70/30, and a fixed 4,000-observation in-sample window. Run on 11 DAX stocks (Continental, SAP, Siemens, Volkswagen, Deutsche Bank, Adidas, Allianz, BASF, Bayer, BMW, Beiersdorf).

### 3. Forward-looking analysis with Monte Carlo
Rolling in-sample optimisation followed by out-of-sample trading, with trade-level Monte Carlo (`nSim = 1000`) built from the in-sample trade distribution. It produces percentile bands for final P&L, max drawdown and longest losing streak, and the realised OoS equity curve is compared against these bands. Run on Deutsche Bank, Continental, SAP, Siemens and Volkswagen.

*Key settings:* `length1 = 22`, `factorIS = 48`, `factorOoS = 40`, `Qumin = 0.05`, `nFutTrades = 100`. 

---

## Results

### Sensitivity analysis: best configuration per stock (**in-sample, best of 432**)

| Stock | Best params (ST period/mult, RSI, SL/TP) | Total P&L | Max DD | P&L / MaxDD | Profit factor | Trades | Win rate |
|---|---|---|---|---|---|---|---|
| Continental | 7 / 3, 14, 2% / 15% | 184.68 € | 45.80 € | 4.03 | 1.47 | 345 | 35.9% |
| SAP | 10 / 3, 10, 5% / 25% | 141.81 € | 28.98 € | 4.89 | 1.33 | 418 | 55.0% |
| Siemens | 7 / 2, 14, 5% / 20% | 151.56 € | 68.42 € | 2.21 | 1.21 | 447 | 41.6% |
| Volkswagen | 10 / 2, 14, 5% / 10% | 252.99 € | 57.88 € | 4.37 | 1.28 | 438 | 44.3% |
| Deutsche Bank | 10 / 2, 14, 5% / 25% | 88.99 € | 18.54 € | 4.80 | 1.25 | 418 | 42.1% |

These are the best results *selected from the grid on the same data they are reported on*, so they are optimistic by construction. For reference, default parameters on Deutsche Bank (ST 10/3, RSI 14, SL 5%, TP 12%) gave 25.73 € total P&L, profit factor 1.09, 304 trades, 46.4% win rate.

### In-sample vs. out-of-sample (Deutsche Bank example)

| Split | IS P&L | OoS P&L | OoS / IS | OoS max DD |
|---|---|---|---|---|
| 90 / 10 | 84.98 € | 5.15 € | 6.1% | -2.47 € |
| 80 / 20 | 81.21 € | 8.72 € | 10.7% | -4.62 € |
| Fixed n = 4000 | 75.48 € | 11.31 € | 15.0% | -4.62 € |

OoS P&L is positive in all tested splits but only a small fraction of the in-sample P&L (6-15%), which points to substantial in-sample optimism. 

### Monte Carlo / forward-looking analysis (Deutsche Bank)

| Percentile | Final P&L | Max DD | Max consecutive losses |
|---|---|---|---|
| 5th | 15.84 € | 1.34 € | 6 |
| 50th | 23.88 € | 2.26 € | 9 |
| 95th | 31.94 € | 4.13 € | 14 |

The forward-looking equity curve ended at 44.12 € after 206 trades, i.e. *above* the 95th percentile of the in-sample-based simulation. This is best read as the strategy doing better than the in-sample trade distribution implied over that window, in a period where the stock itself was in a long decline (buy-and-hold: about -40 €). It is not evidence of a general edge. 

---

## Limitations

Being explicit about these is part of the project:

- **Optimised results are in-sample.** The per-stock "best" parameters come from a 432-point grid searched on the full sample. Only the IS/OoS and forward-looking sections are out-of-sample in the strict sense.
- **Small OoS edge.** OoS P&L is a small fraction of IS P&L on the tested example, and the OoS windows are short (about 530-1,330 daily bars).
- **No transaction costs, slippage or borrow costs** in the headline numbers. With ~300-450 trades per stock and short positions throughout, this matters, so rerun with costs before drawing conclusions.
- **P&L is in absolute euros per share**, not returns, so it is not comparable across stocks with very different price levels. Sharpe ratio and return-based metrics are not reported yet.
- **Monte Carlo assumptions.** Resampling trades assumes they are independent and identically distributed. Real trades cluster by market regime, so the bands are probably too narrow. It quantifies path luck, not whether an edge exists.
- **Selection / survivorship bias.** The stocks are DAX names selected with hindsight, across sideways/bearish/bullish markets.
- **Low win rates, long drawdowns.** Win rates are 36-55% with profit factors of 1.2-1.5, and max-drawdown durations are 1,000-3,000 days, so the strategy has long periods without making new highs.
- **Market-dependence.** The best results come from trending stocks. Choppy, sideways phases are where trend filters usually suffer.
  
## Repository structure

```
LICENSE
Presentation_Project.pdf
README.md

indicators/
  my_RSI.m | test_myRSI.m
  my_ATR.m | test_myATR.m
  my_SuperTrend.m | test_mySuperTrend.m

strategy/
  my_SuperTrend_RSI_Strategy_SLTP.m | test_my_SuperTrend_RSI_Strategy_SLTP.m

analysis/
  mySensitivitySuperTrendRSIStrategy.m | test
  my_IS_OoS_SuperTrendRSIStrategy_SLTP.m | test
  emprand.m
  myMonteCarloSuperTrendRSIStrategyISOoS.m |test
  ForwardLookingAnalysisSuperTrendRSIMC.m |test
```

## How to run

1. Requirements: MATLAB R20XX or later, [toolboxes if any, e.g. Statistics and Machine Learning Toolbox].
2. Place daily price data (`.mat` files, one per stock) in `data/`. Data is not included in this repository, may be the same or arbitrary data.
3. Single backtest: set `FTSname`, the indicator parameters and `SL` / `TP` in `my_SuperTrend_RSI_Strategy_SLTP.m` and run it.
4. Sensitivity grid: run `mySensitivitySuperTrendRSIStrategy.m`.
5. IS/OoS: run `my_IS_OoS_SuperTrendRSIStrategy_SLTP.m` and choose the split in the script (`n = round(size(data,1)*0.90)`, etc.).
6. Forward-looking + Monte Carlo: run `ForwardLookingAnalysisSuperTrendRSIMC.m`.

Each main function has a matching `test_*.m` script.

## Possible further work/extensions I consider
- Adding transaction costs, slippage and borrow costs, plus a sensitivity check to them.
- Reporting return-based metrics (Sharpe, Sortino, CAGR) and a buy-and-hold benchmark for every stock.
- Replacing i.i.d. trade resampling with a block bootstrap.
- Replacing the single IS/OoS split with anchored walk-forward testing and choose parameters with a plateau criterion rather than the single best grid point.
- [Porting the pipeline to Python.]
