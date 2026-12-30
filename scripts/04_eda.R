# Phase 5: Exploratory plots ---------------------------------------------------

library(tidyverse)
library(scales)
dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)

superstore <- readRDS("data/clean/superstore_clean.rds")
theme_set(theme_minimal(base_size = 12))

# Monthly sales: trend and seasonality
monthly <- superstore |> 
  mutate(month = floor_date(order_date, "month")) |> 
  group_by(month) |> 
  summarise(sales= sum(sales), .groups = "drop")

p1 <- ggplot(monthly, aes(month, sales)) + 
  geom_line() + 
  geom_point() + 
  scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") + 
  scale_y_continuous(labels = label_dollar()) + 
  labs(title = "Monthly sales, 2014-2017", x = NULL, y = "Sales")

# Profit by sub-category -------------------------------------------------------
subcat <- superstore |> 
  group_by(sub_category) |> 
  summarise(profit = sum(profit), .groups = "drop")

p2 <- ggplot(subcat, aes(profit, reorder(sub_category, profit), fill = profit >= 0)) + 
  geom_col(show.legend = FALSE) + 
  scale_fill_manual(values = c("TRUE" = "steelblue", "FALSE" = "firebrick")) + 
  scale_x_continuous(labels = label_dollar()) + 
  labs(title = "Profit by Sub-Category", x = "Profit", y = NULL)

# Loss rate by Discount band ---------------------------------------------------
discount_band <- read_csv("outputs/tables/discount_band.csv", show_col_types = FALSE) |>
  mutate(discount_band = fct_inorder(discount_band))

p3 <- ggplot(discount_band, aes(discount_band, loss_rate)) + 
  geom_col(fill = "firebrick") + 
  geom_text(aes(label = percent(loss_rate, accuracy = 0.1)), vjust = -0.4) + 
  scale_y_continuous(labels = label_percent(), limits = c(0,1.1)) + 
  labs(title = "Share of loss-making lines by discount", x = "Discount", y = "Loss Rate")

# Profit by Region and Category ------------------------------------------------
region_cat <- superstore |> 
  group_by(region, category) |> 
  summarise(profit = sum(profit), .groups = "drop")

p4 <- ggplot(region_cat, aes(category, region, fill = profit >= 0)) + 
  geom_tile(colour = "white", show.legend = FALSE) + 
  geom_text(aes(label = dollar(profit, accuracy = 1))) + 
  scale_fill_manual(values = c("TRUE" = "#d6e4f0", "FALSE" = "#ee9a9a")) + 
  labs(title = "Profit by Region and Category", subtitle = "Red marks a loss", x = "Category", y = "Region")

# Show and save all plots ------------------------------------------------------
plots <- list(monthly_sales = p1, subcategory_profit = p2,
              discount_loss_rate = p3, region_category_profit = p4)

for(name in names(plots)) {
  print(plots[[name]])
  ggsave(file.path("outputs/figures", paste0(name, ".png")), plots[[name]],
         width = 8, height = 5, dpi = 150, bg = "white")
}