# Predicting State Tax Revenue Per Capita

Multiple linear regression in R on all 50 states plus D.C. (n = 51), asking whether AI adoption, tech employment and occupational AI exposure explain differences in 2025 state and local tax revenue per person, after controlling for income, tax structure and politics.

Team project for STAT 3220, University of Virginia, Summer 2026, by Manas Niranjan, Tony Le and Aryan Ahmed.

## Key findings

- The final model explains about 73% of the variation in revenue per capita (adjusted R² = 0.726, RMSE ≈ $948, PRESS predictive R² = 0.625).
- Per-capita income is the strongest driver: each extra $10,000 of income goes with about $1,317 more revenue per person.
- States with no income tax collect about $1,409 less per person than progressive-tax states, and Republican-controlled states about $1,336 less than Democrat-controlled ones.
- Once income is controlled for, AI adoption (p = 0.85), tech employment (p = 0.06) and AI-exposure tier show no significant effect. In this 2025 cross-section there is no evidence that AI is already eroding state tax bases.

## Figures

![AI adoption vs. tax revenue per capita](figures/fig1b_ai_adoption.png)

![Residual diagnostics for the final model](figures/fig2_diagnostics.png)

![Box-Cox profile log-likelihood](figures/fig3_boxcox.png)

All seven figures are in `figures/`.

## Data

The dataset (`state_tax_data.csv`, 51 rows) is not included in this repo. It merged public government and policy data: Census QTAX (tax revenue), BEA (population and per-capita income), Census BTOS (business AI adoption), BLS CES (tech employment), BLS OEWS with ILO (2023) generative-AI exposure scores (exposure tier), BLS LAUS (unemployment), Tax Foundation (income-tax structure), U.S. Department of Labor (right-to-work) and NCSL (party control). The full data dictionary is Appendix A of the report, and Appendix B shows its first rows. To rebuild it, pull the 2025 values (2023 for tech employment and AI exposure) from those sources into one row per state with the column names used in `analysis.R`.

The AI-exposure tier was built by weighting each state's occupation-group employment shares by the ILO exposure score for that group, then splitting states into Low, Medium and High tiers.

## Methods

1. Exploratory analysis: summary statistics, correlations, group means and plots.
2. Full model with 8 predictors, checked for multicollinearity with generalized VIF (all below 4).
3. Backward elimination by AIC, keeping the three research variables and income in the model.
4. Diagnostics: residual plots, Shapiro-Wilk, Breusch-Pagan, leverage and Cook's distance (D.C. is the most influential point, D = 0.42).
5. Box-Cox transformation (λ ≈ −0.79) and a log-response robustness check, which kept every coefficient's sign and significance.
6. Assessment with adjusted R², RMSE and PRESS, plus an example prediction with confidence and prediction intervals.

## Files

| File | What it is |
|---|---|
| `analysis.R` | The full analysis, top to bottom |
| `report.pdf` | The written report with appendices |
| `figures/` | The report's seven figures |

## How to run

Install R, then in R:

```r
install.packages(c("car", "lmtest"))
setwd("path/to/this/folder")
source("analysis.R", echo = TRUE)
```

The script expects `state_tax_data.csv` in the same folder, so it runs only once you have rebuilt the dataset.

## Limitations

The sample is small with correlated predictors, the design is cross-sectional so results are associations rather than causal effects, and D.C. is a structural outlier. A multi-year state panel would be the natural next step.
