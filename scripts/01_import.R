# ---- Phase 2: Import and inspect ----

# Load packages
library(tidyverse)
library(janitor)
library(skimr)

# Import raw data
superstore_raw <- read_csv("data/raw/superstore.csv", locale = locale(encoding = "latin1"))

# 1. Structure: column names, types, sample values
glimpse(superstore_raw)

# 2. First rows
head(superstore_raw)

# 3. Full profile: missing, unique values, distribution
skim(superstore_raw)

# 4. Duplicate rows
sum(duplicated(superstore_raw))

# 5. Numeric summary
superstore_raw |> 
  select(Sales, Quantity, Discount, Profit) |> 
  summary()

# 6. Category counts
superstore_raw |>
  count(Category, `Sub-Category`, sort = TRUE)

# 7. Preview tidy column names (not saved yet)
superstore_raw |> clean_names() |> names()