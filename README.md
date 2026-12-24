# Superstore Sales Analysis in R

End-to-end retail data analysis: cleaning, wrangling, EDA, statistical tests,
regression, classification, time series forecast, customer segmentation, dashboard.

## Business questions
1. Which categories and regions lose money?
2. Does discount reduce profit?
3. Which customers drive revenue?
4. What will sales look like over next 6 months?
5. Which orders likely end in loss?

## Dataset
Sample Superstore: 9,994 order lines, 21 columns, orders 2014-2017.
Source: Kaggle, `vivek468/superstore-dataset-final`.

## Project structure
```
data/raw/        original CSV, never edited
data/clean/      cleaned data, RDS and CSV
scripts/         numbered R scripts, run in order
outputs/         tables and figures
reports/         Quarto report
```

## How to reproduce
1. Clone repo
2. Open `superstore-sales-analysis.Rproj` in RStudio
3. Run `renv::restore()`
4. Run scripts in `scripts/` in numbered order

## Progress
- [x] Phase 1 Setup
- [x] Phase 2 Import and inspect
- [x] Phase 3 Cleaning
- [ ] Phase 4 Wrangling
- [ ] Phase 5 EDA and visualization
- [ ] Phase 6 Statistical tests
- [ ] Phase 7 Regression and classification
- [ ] Phase 8 Time series forecast
- [ ] Phase 9 Customer clustering
- [ ] Phase 10 Report and dashboard

## Key findings
Added after analysis completes.