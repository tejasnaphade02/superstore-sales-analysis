# ---- Phase 4: Wrangling and Summary Tables

library(tidyverse)
library(lubridate)

superstore <- readRDS("data/clean/superstore_clean.rds")
superstore

# Overall KPIs -----------------------------------------------------------------
kpi <- superstore |> 
  summarise(
      total_sales = sum(sales),
      total_profit = sum(profit),
      margin = total_profit / total_sales,
      orders = n_distinct(order_id),
      customers = n_distinct(customer_id),
      avg_discount = mean(discount),
      loss_rate = mean(profit < 0)
  )

kpi

# Yearly trend with growth -----------------------------------------------------
yearly <- superstore |> 
  group_by(order_year) |> 
  summarise(
    sales = sum(sales),
    profit = sum(profit),
    orders = n_distinct(order_id),
    .groups = "drop"
  ) |> 
  mutate(
    margin = profit / sales,
    sales_yoy = sales / lag(sales) - 1,
    profit_yoy = profit / lag(profit) - 1
  )

yearly

# Category and sub-category ----------------------------------------------------
subcat <- superstore |> 
  group_by(category, sub_category) |> 
  summarise(
    sales = sum(sales),
    profit = sum(profit),
    avg_discount = mean(discount),
    .groups = "drop"
  ) |> 
  mutate(margin = profit / sales) |> 
  arrange(profit)

subcat

# Region and segment -----------------------------------------------------------
region <- superstore |> 
  group_by(region) |> 
  summarise(
    sales = sum(sales),
    profit = sum(profit),
    .groups = "drop"
  ) |> 
  mutate(margin = profit / sales)

region

segment <- superstore |> 
  group_by(segment) |> 
  summarise(
    sales = sum(sales),
    profit = sum(profit),
    .groups = "drop"
  ) |> 
  mutate(margin = profit / sales)

segment

# State ranking: top 5 and bottom 5 --------------------------------------------
state_profit <- superstore |> 
  group_by(state) |> 
  summarise(
    sales = sum(sales),
    profit = sum(profit),
    .groups = "drop"
  ) |> 
  mutate(margin = profit / sales)

bind_rows(
  slice_max(state_profit, profit, n = 5) |> mutate(group = "Top 5"),
  slice_min(state_profit, profit, n = 5) |> mutate(group = "Bottom 5"),
)

# Discount bands ---------------------------------------------------------------
discount_band <- superstore |> 
  mutate(
    discount_band = cut(
      discount,
      breaks = c(-Inf, 0, 0.2, 0.4, Inf),
      labels = c("0%", "0-20%", "20-40%", ">40%")
    )
  ) |> 
  group_by(discount_band) |> 
  summarise(
    rows = n(),
    sales = sum(sales),
    profit = sum(profit),
    margin = profit / sales,
    loss_rate = mean(profit < 0),
    .groups = "drop"
  )

discount_band

# Reshape: wide table, year x category sales -----------------------------------
sales_year_cat <- superstore |> 
  group_by(order_year, category) |> 
  summarise(sales = sum(sales),.groups = "drop") |>
  pivot_wider(names_from = category, values_from = sales)

sales_year_cat

# Order-level table (one row per order) ----------------------------------------
orders <- superstore |> 
  group_by(order_id, order_date, customer_id, segment, region) |> 
  summarise(
    items = n(),
    sales = sum(sales),
    profit = sum(profit),
    .groups = "drop"
  )

orders
nrow(orders) == n_distinct(superstore$order_id)

# Customer Table + RFM base ----------------------------------------------------
snapshot <- max(superstore$order_date) + 1

customers <- superstore |> 
  distinct(customer_id, customer_name, segment)

customers
nrow(customers) == n_distinct(superstore$customer_id)

rfm <- orders |> 
  group_by(customer_id) |> 
  summarise(
    recency = as.integer(snapshot - max(order_date)),
    frequency = n(),
    monetary = sum(sales),
    profit = sum(profit),
    .groups = "drop"
  ) |> 
  left_join(customers, by = "customer_id")

rfm

# Top customers and Pareto (80/20) ---------------------------------------------
slice_max(rfm, monetary, n = 10)

pareto <- rfm |> 
  arrange(desc(monetary)) |> 
  mutate(
    rank = row_number(),
    cum_share = cumsum(monetary) / sum(monetary)
  )

pareto |> filter(cum_share >= 0.8) |> slice_head(n = 1)

# Save outputs -----------------------------------------------------------------
write_csv(kpi, "outputs/tables/kpi.csv")
write_csv(yearly, "outputs/tables/yearly.csv")
write_csv(subcat, "outputs/tables/subcategory.csv")
write_csv(region, "outputs/tables/region.csv")
write_csv(state_profit, "outputs/tables/state.csv")
write_csv(discount_band, "outputs/tables/discount_band.csv")

saveRDS(orders, "data/clean/orders.rds")
saveRDS(rfm, "data/clean/rfm.rds")