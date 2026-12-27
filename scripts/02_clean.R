# ---- Phase 3: Cleaning ----

# Load packages
library(tidyverse)
library(janitor)
library(skimr)

# Import raw data
superstore_raw <- read_csv("data/raw/superstore.csv", 
                           locale = locale(encoding = "windows-1252"), 
                           show_col_types = FALSE)

# 1. Clean
superstore_clean <- superstore_raw |> clean_names()

superstore_clean <- superstore_clean |> 
  select(-row_id, -country) |>
  mutate(
    # text to date
    order_date = mdy(order_date),
    ship_date = mdy(ship_date),
    
    # restore leading zeroes
    postal_code = str_pad(postal_code, width = 5, side = "left", pad = "0"),
    
    # text to factor
    ship_mode = factor(ship_mode, 
                       levels = c("Same Day", "First Class", "Second Class", "Standard Class")),
    
    across(c(segment, region, category, sub_category), as.factor)
    ) |> 
  # Feature engineering
  mutate(
    ship_days = as.integer(ship_date - order_date),
    order_year = year(order_date),
    order_month = month(order_date, label = TRUE),
    order_ym = floor_date(order_date, unit = "month"),
    profit_margin = profit / sales,
    profit_flag = factor(if_else(profit < 0, "Loss", "Profit"), levels = c("Profit", "Loss"))
  )

# Validation Checks
sum(is.na(superstore_clean$order_date))
sum(is.na(superstore_clean$ship_date))
range(superstore_clean$order_date)
all(superstore_clean$ship_days >= 0)
table(str_length(superstore_clean$postal_code))
all(superstore_clean$sales > 0)
sum(is.infinite(superstore_clean$profit_margin))

# Product ID vs Product Name mismatch
superstore_clean |> 
  distinct(product_id, product_name) |> 
  count(product_id, sort = TRUE) |> 
  filter(n > 1)

# Quick answers
superstore_clean |> count(profit_flag) |> mutate(pct = n / sum(n))
summary(superstore_clean$ship_days)

# Inspect result
glimpse(superstore_clean)

# Save cleaned data
dir.create("data/clean", showWarnings = FALSE)
saveRDS(superstore_clean, "data/clean/superstore_clean.rds")
write_csv(superstore_clean, "data/clean/superstore_clean.csv")