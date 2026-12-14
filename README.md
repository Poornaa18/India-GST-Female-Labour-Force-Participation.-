# The Causal Impact of India's 2017 GST Reform on Female Labour Force Participation

**MSc Economics and International Financial Economics dissertation, University of Warwick (September 2026)**

## Overview

India's female labour force participation rate rose from 23.3% in 2017-18 to 37.0% in 2022-23, right after the Goods and Services Tax (GST) replaced more than 17 central and state indirect taxes in July 2017. This project tests whether states that were more exposed to the reform saw bigger gains in women's participation.

It is, to the best of my knowledge, the first quasi-experimental study of how India's GST affected women's labour market outcomes. It links the gender and taxation literature with research on female participation.

## Data

- **Outcome:** female labour force participation rate (age 15+, usual status), PLFS Annual Reports 2017-18 to 2022-23, MoSPI
- **Treatment:** each state's pre-GST reliance on sales tax and VAT as a share of own tax revenue, from RBI State Finances 2016-17 (range 34.6% to 84.7%)
- **Panel:** balanced, 30 states x 6 survey years = 180 observations
- **Sector check:** PLFS unit-level records for women's employment in textiles, apparel, food processing and retail

## Method

- Continuous difference-in-differences with state and year fixed effects
- Standard errors clustered at state level
- Robustness checks: dropping the COVID year and using a binary high/low exposure treatment
- Event study to test for parallel trends, plus a placebo reform date

## Key findings

| Specification | DiD coefficient | Std. error | p-value |
|---|---|---|---|
| Baseline | 0.047 | 0.119 | 0.696 |
| Excluding COVID year | 0.021 | 0.121 | 0.865 |
| Binary treatment | 1.016 | 2.480 | 0.685 |
| Placebo (2021-22) | -0.081 | 0.145 | 0.582 |

- The effect is small, positive and not statistically significant in every specification
- Event-study and placebo tests support the identifying assumption
- The same null holds inside female-dominated sectors (0.069, p = 0.37)
- States with more exposure to the GST did not see larger gains in female participation. Because the reform hit every state at once, a common nationwide effect cannot be ruled out

## Files

| File | Description |
|---|---|
| `India_GST_Reform_and_Female_Labour_Force_Participation.pdf` | Full MSc dissertation |
| `DiD_Analysis.do` | Stata code: data preparation, DiD regressions, placebo test, event study and summary statistics |
| `DiD_Results.txt` | Stata output log |

## Tools

Stata (reghdfe, estout, coefplot), Excel

## Author

Poornaa Ubale, MSc Economics and International Financial Economics, University of Warwick
