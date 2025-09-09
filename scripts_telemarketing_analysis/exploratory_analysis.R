#!/usr/bin/env Rscript

# ============================================================================
# Bank Telemarketing Data Analysis
# Script 2: Exploratory Data Analysis
# Author: Ved Redkar
# Date: 2025-01-13
# ============================================================================

# Load required libraries
library(tidyverse)
library(ggplot2)
library(corrplot)
library(gridExtra)
library(knitr)

# Install ggthemes if not available
if (!requireNamespace("ggthemes")) install.packages("ggthemes")
library(ggthemes)

# Install corrplot if not available
if (!requireNamespace("corrplot")) install.packages("corrplot")
library(corrplot)

# Load cleaned data from previous script
my_data <- readRDS("data/processed/my_data.rds")

# ============================================================================
# NUMERICAL SUMMARY
# ============================================================================

# Summary statistics for numeric variables
numeric_summary <- my_data %>%
  select_if(is.numeric) %>%
  summary()

# Display summary table
kable(numeric_summary, caption = "Summary Statistics for Numeric Variables")

# ============================================================================
# AGE DISTRIBUTION
# ============================================================================

# Age Distribution by Deposit Status
ggplot(my_data, aes(x = age, fill = y)) +
  geom_histogram(binwidth = 5, position = "dodge", alpha = 0.8, color = "black") +
  scale_fill_manual(values = c("#1f77b4", "#ff7f0e")) +
  labs(
    title = "Age Distribution by Deposit Status",
    x = "Age",
    y = "Count",
    fill = "Deposit Status"
  ) +
  theme_minimal(base_size = 11) + 
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 12), 
    panel.border = element_rect(color = "black", fill = NA, size = 1), 
    panel.grid.major = element_line(color = "gray85"), 
    panel.grid.minor = element_blank(), 
    axis.text = element_text(size = 10), 
    legend.position = "top", 
    legend.title = element_text(face = "bold"), 
    legend.text = element_text(size = 10) 
  )

# Age Distribution Histogram (alternative version)
ggplot(my_data, aes(x = age, fill = y)) +
  geom_histogram(binwidth = 5, position = "dodge", alpha = 0.7) +
  labs(title = "Age Distribution by Deposit Status",
       x = "Age",
       y = "Count",
       fill = "Deposit Status") +
  theme_minimal()

# ============================================================================
# CAMPAIGN CONTACTS AND DEPOSIT STATUS
# ============================================================================

# Campaign contacts by deposit status
ggplot(my_data, aes(x = campaign, fill = y)) +
  geom_bar(position = "dodge", alpha = 0.8, color = "black") + 
  labs(
    title = "Number of Campaign Contacts by Deposit Status",
    x = "Number of Contacts",
    y = "Count",
    fill = "Deposit Status"
  ) +
  scale_fill_manual(values = c("#4CAF50", "#FF5722")) + 
  theme_minimal(base_size = 10) + 
  theme(
    plot.title = element_text(hjust = 0.5, size = 12, face = "bold"), 
    panel.border = element_rect(color = "black", fill = NA, size = 1), 
    panel.grid.major = element_line(color = "gray90"), 
    panel.grid.minor = element_blank(), 
    legend.position = "top", 
    legend.title = element_text(face = "bold"), 
    legend.text = element_text(size = 10) 
  )

# Campaign Contacts vs. Deposit Status (alternative version)
ggplot(my_data, aes(x = campaign, fill = y)) +
  geom_bar(position = "dodge", alpha = 0.7) +
  labs(title = "Number of Campaign Contacts by Deposit Status",
       x = "Number of Contacts",
       y = "Count",
       fill = "Deposit Status") +
  theme_minimal()

# ============================================================================
# DISTRIBUTION OF TARGET VARIABLE
# ============================================================================

# Distribution of target variable
ggplot(my_data, aes(x = y)) +
  geom_bar(fill = "#4CAF50", color = "black", alpha = 0.8) + 
  labs(
    title = "Distribution of Target Variable (Deposit)",
    x = "Deposit Status",
    y = "Count"
  ) +
  theme_minimal(base_size = 10) + 
  theme(
    plot.title = element_text(hjust = 0.5, size = 12, face = "bold"), 
    panel.border = element_rect(color = "black", fill = NA, size = 1), 
    panel.grid.major = element_line(color = "gray90"), 
    panel.grid.minor = element_blank(), 
    axis.text = element_text(size = 10),
    axis.title = element_text(size = 10), 
    legend.position = "none" 
  )

# Response variable distribution
response_dist <- table(my_data$y)
response_prop <- prop.table(response_dist) * 100

# Response distribution (alternative version)
ggplot(my_data, aes(x = y)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Distribution of Target Variable (Deposit)",
       x = "Deposit Status",
       y = "Count") +
  theme_minimal()

# ============================================================================
# CORRELATION MATRIX
# ============================================================================

# Computing correlation matrix for numeric variables
numeric_vars <- my_data %>% select_if(is.numeric)
correlation_matrix <- cor(numeric_vars)

# Setting graphical parameters to add a border
par(mar = c(1, 1, 2, 1), bg = "white", xpd = TRUE)

# Create correlation plot
corrplot(
  correlation_matrix,
  method = "color",               
  type = "upper",                 
  addCoef.col = "black",          
  tl.col = "black",               
  tl.cex = 0.8,                   
  number.cex = 0.7,               
  col = colorRampPalette(c("red", "white", "blue"))(200), 
  title = "Correlation Matrix of Numeric Variables",      
  mar = c(0, 0, 2, 0)             
)

cat("Exploratory Data Analysis completed successfully.\n")