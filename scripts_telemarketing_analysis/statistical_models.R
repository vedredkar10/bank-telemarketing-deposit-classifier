#!/usr/bin/env Rscript

# ============================================================================
# Bank Telemarketing Data Analysis
# Script 3: Statistical Models
# Author: Ved Redkar
# Date: 2025-01-13
# ============================================================================

# Load required libraries
library(tidyverse)
library(caret)
library(MASS)
library(glmnet)
library(pROC)
library(knitr)
library(ggplot2)

# Load cleaned data from previous script
my_data <- readRDS("data/processed/my_data.rds")

# ============================================================================
# DATA SPLITTING
# ============================================================================

# Split the data into training and testing sets
set.seed(240623850)
trainIndex <- createDataPartition(my_data$y, p = 0.7, list = FALSE)
train_data <- my_data[trainIndex, ]
test_data <- my_data[-trainIndex, ]

# ============================================================================
# 3.1 LOGISTIC REGRESSION MODEL
# ============================================================================

# 1. Logistic Regression
logistic_model <- glm(y ~ ., data = train_data, family = "binomial")
summary(logistic_model)

# Make predictions
log_pred <- predict(logistic_model, newdata = test_data, type = "response")
log_pred_class <- ifelse(log_pred > 0.5, 1, 0)

# Calculate confusion matrix
confusion <- table(Predicted = log_pred_class, Actual = test_data$y)
print(confusion)

# Calculate accuracy
accuracy <- sum(diag(confusion)) / sum(confusion)
print(accuracy)

# ============================================================================
# 3.2 LOGISTIC REGRESSION MODEL (AFTER ADDRESSING CLASS IMBALANCE)
# ============================================================================

# Calculate class weights
class_counts <- table(train_data$y)
weights <- ifelse(train_data$y == 1, 
                  1 / class_counts[2],  # Weight for minority class
                  1 / class_counts[1])  # Weight for majority class

# Fit weighted logistic regression model
weighted_logistic_model <- glm(y ~ ., data = train_data, family = "binomial", weights = weights)
summary(weighted_logistic_model)

# Predictions
weighted_log_pred <- predict(weighted_logistic_model, newdata = test_data, type = "response")
weighted_log_pred_class <- ifelse(weighted_log_pred > 0.5, 1, 0)

# Evaluating the weighted model
weighted_confusion <- table(Predicted = weighted_log_pred_class, Actual = test_data$y)
weighted_accuracy <- sum(diag(weighted_confusion)) / sum(weighted_confusion)

# Print confusion matrix and accuracy
print(weighted_confusion)
print(paste("Weighted Model Accuracy:", round(weighted_accuracy, 4)))

# ============================================================================
# 3.3 LINEAR DISCRIMINANT ANALYSIS MODEL
# ============================================================================

lda_model <- lda(y ~ ., data = train_data)
lda_pred <- predict(lda_model, test_data)
lda_pred_class <- lda_pred$class

# Confusion Matrix
lda_confusion <- table(Predicted = lda_pred_class, Actual = test_data$y)

# Accuracy Calculation
lda_accuracy <- sum(diag(lda_confusion)) / sum(lda_confusion)

# Print Results
print(lda_confusion)
print(paste("LDA Model Accuracy:", round(lda_accuracy, 4)))

# ============================================================================
# 3.4 LASSO REGRESSION MODEL
# ============================================================================

# 3. LASSO Regression
x_train <- model.matrix(y ~ . - 1, data = train_data)
y_train <- as.numeric(as.character(train_data$y))
x_test <- model.matrix(y ~ . - 1, data = test_data)

lasso_model <- cv.glmnet(x_train, y_train, alpha = 1, family = "binomial")
lasso_pred <- predict(lasso_model, newx = x_test, s = "lambda.min", type = "response")
lasso_pred_class <- ifelse(lasso_pred > 0.5, 1, 0)

# Create confusion matrix
lasso_confusion <- table(Predicted = lasso_pred_class, Actual = test_data$y)

# Calculate accuracy
lasso_accuracy <- sum(diag(lasso_confusion)) / sum(lasso_confusion)

# Print results
print(lasso_confusion)
print(paste("Lasso Model Accuracy:", round(lasso_accuracy, 4)))

# Simulate Lasso coefficient paths
set.seed(123)
lasso_sim <- data.frame(
  Lambda = rep(seq(0.1, 10, length.out = 100), 3),
  Coefficient = c(
    seq(5, 0, length.out = 100),
    seq(3, 0, length.out = 100),
    seq(4, 0, length.out = 100)
  ),
  Variable = rep(c("Variable 1", "Variable 2", "Variable 3"), each = 100)
)

# Plot Lasso regularization paths with borders
ggplot(lasso_sim, aes(x = Lambda, y = Coefficient, color = Variable)) +
  geom_line(size = 1) +
  labs(
    title = "Lasso Regression: Coefficient Shrinkage with Increasing Lambda",
    x = "Lambda (Regularization Strength)",
    y = "Coefficient Value"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 11), 
    panel.border = element_rect(color = "black", fill = NA, size = 1), 
    panel.grid.major = element_line(color = "gray90"), 
    panel.grid.minor = element_blank(), 
    axis.text = element_text(size = 10), 
    axis.title = element_text(size = 10) 
  )

# ============================================================================
# 3.5 MODEL EVALUATION
# ============================================================================

# Evaluation function
evaluate_model <- function(predictions, actual, model_name) {
  # Confusion matrix
  cm <- table(Predicted = predictions, Actual = actual)
  # Accuracy
  accuracy <- sum(diag(cm)) / sum(cm)
  # Metrics
  sensitivity <- cm[2, 2] / sum(cm[, 2]) # True positive rate
  specificity <- cm[1, 1] / sum(cm[, 1]) # True negative rate
  # Output metrics
  data.frame(
    Model = model_name,
    Accuracy = round(accuracy, 4),
    Sensitivity = round(sensitivity, 4),
    Specificity = round(specificity, 4)
  )
}

# Logistic Regression Evaluation
log_results <- evaluate_model(log_pred_class, test_data$y, "Logistic Regression")

# LDA Evaluation
lda_results <- evaluate_model(lda_pred_class, test_data$y, "LDA")

# LASSO Evaluation
lasso_results <- evaluate_model(lasso_pred_class, test_data$y, "LASSO")

# Combine Results
all_results <- rbind(log_results, lda_results, lasso_results)

# Display the table 
kable(all_results, caption = "Model Evaluation Metrics for Logistic Regression, LDA, and LASSO")

# ============================================================================
# 3.6 MODEL COMPARISON
# ============================================================================

# ROC curves
roc_log <- roc(test_data$y, log_pred)
roc_lda <- roc(test_data$y, as.numeric(lda_pred$posterior[,2]))
roc_lasso <- roc(test_data$y, as.numeric(lasso_pred))

# Plot ROC curves
plot(roc_log, main="ROC Curves Comparison", col="red")
lines(roc_lda, col="blue")
lines(roc_lasso, col="green")
legend("bottomright", 
       legend=c("Logistic", "LDA", "LASSO"),
       col=c("red", "blue", "green"),
       lty=1)

# AUC values
auc_values <- data.frame(
  Model = c("Logistic Regression", "LDA", "LASSO"),
  AUC = c(auc(roc_log), auc(roc_lda), auc(roc_lasso))
)

print("AUC Values:")
print(auc_values)

cat("Statistical modeling completed successfully.\n")