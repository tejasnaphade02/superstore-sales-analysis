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
Row IDs 3406 and 3407 are identical apart from the ID. Both are kept.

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
- [x] Phase 4 Wrangling
- [x] Phase 5 EDA and visualization
- [ ] Phase 6 Statistical tests
- [ ] Phase 7 Regression and classification
- [ ] Phase 8 Time series forecast
- [ ] Phase 9 Customer clustering
- [ ] Phase 10 Report and dashboard

## Key findings
- Sales are lowest early each year and high in September, November and December, with the biggest peaks in 2016 and 2017.
- Copiers, Phones and Accessories earn the most profit, while Tables (about -$17,700), Bookcases and Supplies lose money.
- Losses are strongly linked to discounts: none with no discount, 13.8% of lines up to 20%, 90.2% from there to 40%, and 100% above 40%.
- Furniture earns far less than the other categories in every region, and Central Furniture is the only loss-making combination (-$2,871).
- Ten states lose money, led by Texas (about -$25,700), Ohio and Pennsylvania, while California and New York earn the most.
- Sales are less concentrated than the 80/20 rule suggests: the top 20% of customers bring about 48% of sales, and it takes half of all customers to reach 80%.
- The median profit margin is positive at discounts up to 20% and negative from 30% upwards.