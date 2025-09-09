#!/usr/bin/env Rscript

# ============================================================================
# Bank Telemarketing Data Analysis
# Script 1: Data Cleaning
# Author: Ved Redkar
# Date: 2025-01-13
# ============================================================================

# Load required libraries
library(tidyverse)    # Data manipulation
library(ggplot2)      # Advanced visualization
library(corrplot)     # Correlation visualization
library(gridExtra)    # Arranging plots
library(knitr)        # Table formatting

# Load data
load("/Users/vedredkar/Documents/Stats For Business/telemarketing.RData")

# Set seed for reproducibility and sample data
set.seed(240623850) # Student number for reproducibility
take_rows <- sample(1:nrow(telemarketing), 5000, replace = FALSE)
my_data <- telemarketing[take_rows, ]

# ============================================================================
# DATA PREPROCESSING
# ============================================================================

# Remove rows where housing values are "Unknown"
my_data <- my_data %>%
  filter(housing != "unknown")

# Factorize variables after cleaning
my_data <- my_data %>%
  mutate(
    marital = factor(marital, levels = c(0, 1), labels = c("Not Married", "Married")),
    default = factor(default, levels = c(0, 1), labels = c("No Default", "Default")),
    housing = factor(housing),
    contact = factor(contact, levels = c(0, 1), labels = c("Landline", "Mobile")),
    y = factor(y, levels = c("no", "yes"), labels = c("No Deposit", "Deposit"))
  )

# Create missing values summary
missing_summary <- data.frame(
  Variable = names(my_data),
  Missing_Count = colSums(is.na(my_data)),
  Missing_Percentage = round(colSums(is.na(my_data)) / nrow(my_data) * 100, 2)
)
print(missing_summary, row.names = FALSE)

# Convert housing to binary: 0 = "no", 1 = "yes"
my_data$housing <- ifelse(my_data$housing == "yes", 1, 0)
cat("'housing' column has been converted to binary values (0 = no, 1 = yes).\n")

# Convert y (target variable) to binary factor
my_data$y <- as.factor(my_data$y)
levels(my_data$y) <- c(0, 1)  
cat("The 'y' column has been successfully converted to a binary factor.\n")

# Convert default to binary
my_data$y <- as.factor(my_data$y)
levels(my_data$default) <- c(0, 1)  
cat("The 'default' column has been successfully converted to a binary factor.\n")

# Convert contact to binary
my_data$y <- as.factor(my_data$y)
levels(my_data$contact) <- c(0, 1)  
cat("The 'contact' column has been successfully converted to a binary factor.\n")

# Convert marital to binary
my_data$y <- as.factor(my_data$y)
levels(my_data$marital) <- c(0, 1)  
cat("The 'marital' column has been successfully converted to a binary factor.\n")

# Display structure of cleaned data
str(my_data)

# Save cleaned data for next scripts
if (!dir.exists("data/processed")) dir.create("data/processed", recursive = TRUE)
saveRDS(my_data, "data/processed/my_data.rds")
cat("Cleaned data saved to data/processed/my_data.rds\n")
