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

# State profit: 10 best and 10 worst -------------------------------------------
state_profit <- read_csv("outputs/tables/state.csv", show_col_types = FALSE)

top_bottom <- bind_rows(
  slice_max(.data = state_profit, order_by = profit, n = 10),
  slice_min(.data = state_profit, order_by = profit, n = 10)
)

p5 <- ggplot(top_bottom, aes(profit, reorder(state, profit), fill = profit >= 0)) +
  geom_col(show.legend = FALSE) +
  scale_fill_manual(values = c("TRUE" = "steelblue", "FALSE" = "firebrick")) +
  scale_x_continuous(labels = label_dollar()) +
  labs(title = "10 most and 10 least profitable states", x = "Profit", y = "State")

# Customer concentration -------------------------------------------------------
pareto <- readRDS("data/clean/rfm.rds") |> 
  arrange(desc(monetary)) |> 
  mutate(
    customer_share = row_number() / n(),
    sales_share = cumsum(monetary) / sum(monetary)
    )

p6 <- ggplot(data = pareto, mapping = aes(x = customer_share, y = sales_share)) + 
  geom_line(linewidth = 1) + 
  geom_hline(yintercept = 0.8, linetype = "dashed") + 
  geom_vline(xintercept = 0.2, linetype = "dashed") + 
  scale_x_continuous(labels = label_percent()) + 
  scale_y_continuous(labels = label_percent()) + 
  labs(title = "Share of sales by share of customers",
       subtitle = "Dashed lines mark the 80/20 rule",
       x = "Customers, biggest spenders first",
       y = "Share of sales")

# Profit margin by discount ----------------------------------------------------
p7 <- ggplot(superstore, aes(x = factor(discount), y = profit_margin)) + 
  geom_boxplot(outlier.size = 0.5) + 
  geom_hline(yintercept = 0, linetype = "dashed", colour = "firebrick") + 
  scale_x_discrete(labels = function(x) percent(as.numeric(x), accuracy = 1)) + 
  scale_y_continuous(labels = label_percent()) + 
  labs(title = "Profit margin by Discount Level", x = "Discount", y = "Profit Margin")

# Show and save new plots ------------------------------------------------------
more_plots <- list(state_profit = p5, customer_pareto = p6, discount_margin = p7)

for (name in names(more_plots)) {
  print(more_plots[[name]])
  ggsave(file.path("outputs/figures", paste0(name, ".png")), more_plots[[name]],
         width = 8, height = 5, dpi = 150, bg = "white")
}