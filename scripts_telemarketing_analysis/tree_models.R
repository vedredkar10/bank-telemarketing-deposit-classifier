#!/usr/bin/env Rscript

# ============================================================================
# Bank Telemarketing Data Analysis
# Script 4: Tree-Based Models
# Author: Ved Redkar
# Date: 2025-01-13
# ============================================================================

# Load required libraries
library(rpart)
library(rpart.plot)
library(randomForest)
library(xgboost)
library(pROC)
library(caret)
library(knitr)

# Load cleaned data and train/test split from previous script
my_data <- readRDS("data/processed/my_data.rds")

# Recreate train/test split (ensuring consistency with previous script)
set.seed(240623850)
trainIndex <- createDataPartition(my_data$y, p = 0.7, list = FALSE)
train_data <- my_data[trainIndex, ]
test_data <- my_data[-trainIndex, ]

# ============================================================================
# CLASS IMBALANCE CHECK
# ============================================================================

# First, let's check class imbalance in training data
table(train_data$y)
prop.table(table(train_data$y))

# ============================================================================
# 4.1 DECISION TREE MODEL
# ============================================================================

# 1. Decision Tree
dt_model <- rpart(y ~ ., data = train_data, method = "class",
                  control = rpart.control(cp = 0.01))

# Visualize the decision tree
rpart.plot(dt_model, extra = 1)

# Get decision tree predictions
dt_pred <- predict(dt_model, test_data, type = "class")

# Create confusion matrix
dt_confusion <- table(Predicted = dt_pred, Actual = test_data$y)

# Calculate accuracy
dt_accuracy <- sum(diag(dt_confusion)) / sum(dt_confusion)

# Print confusion matrix and accuracy
print(dt_confusion)
print(paste("Decision Tree Model Accuracy:", round(dt_accuracy, 4)))

# ============================================================================
# 4.2 RANDOM FOREST
# ============================================================================

# 2. Random Forest
rf_model <- randomForest(y ~ ., data = train_data,
                         ntree = 500,
                         importance = TRUE)

# Get variable importance
varImpPlot(rf_model)

# Get random forest predictions
rf_pred <- predict(rf_model, test_data)

# Create confusion matrix
rf_confusion <- table(Predicted = rf_pred, Actual = test_data$y)

# Calculate accuracy
rf_accuracy <- sum(diag(rf_confusion)) / sum(rf_confusion)

# Print confusion matrix and accuracy
print(rf_confusion)
print(paste("Random Forest Model Accuracy:", round(rf_accuracy, 4)))

# ============================================================================
# 4.3 XGBOOST MODEL
# ============================================================================

# 3. XGBoost
# Prepare data for XGBoost
train_matrix <- model.matrix(y ~ . - 1, data = train_data)
test_matrix <- model.matrix(y ~ . - 1, data = test_data)

xgb_train <- xgb.DMatrix(data = train_matrix, 
                         label = as.numeric(as.character(train_data$y)))
xgb_test <- xgb.DMatrix(data = test_matrix, 
                        label = as.numeric(as.character(test_data$y)))

# Setting parameters
params <- list(
  objective = "binary:logistic",
  eta = 0.1,
  max_depth = 6,
  min_child_weight = 1,
  subsample = 0.8
)

# Train XGBoost model
xgb_model <- xgb.train(
  params = params,
  data = xgb_train,
  nrounds = 100,
  watchlist = list(train = xgb_train, test = xgb_test),
  early_stopping_rounds = 10,
  verbose = 0
)

# Get XGBoost predictions
xgb_pred <- predict(xgb_model, xgb_test)
xgb_pred_class <- factor(ifelse(xgb_pred > 0.5, 1, 0))

# Create evaluation function
evaluate_model <- function(predictions, actual, model_name) {
  cm <- confusionMatrix(predictions, actual)
  roc_obj <- roc(as.numeric(as.character(actual)), 
                 as.numeric(as.character(predictions)))
  metrics <- data.frame(
    Model = model_name,
    Accuracy = cm$overall["Accuracy"],
    Sensitivity = cm$byClass["Sensitivity"],
    Specificity = cm$byClass["Specificity"],
    F1_Score = cm$byClass["F1"],
    AUC = auc(roc_obj)
  )
  return(list(metrics = metrics, confusion_matrix = cm$table))
}

# Actual labels 
actual_labels <- factor(test_data$y, levels = c(0, 1))

# Evaluate XGBoost Model
xgb_evaluation <- evaluate_model(xgb_pred_class, actual_labels, "XGBoost")

# Print results
print(xgb_evaluation$metrics) # Accuracy, Sensitivity, Specificity, F1, and AUC
print(xgb_evaluation$confusion_matrix) # Confusion matrix

# ============================================================================
# MODEL EVALUATION COMPARISON
# ============================================================================

# Function to evaluate models
evaluate_tree_models <- function(predictions, actual, model_name) {
  library(caret)
  library(pROC)
  cm <- confusionMatrix(predictions, actual)
  roc_obj <- roc(as.numeric(as.character(actual)), as.numeric(as.character(predictions)))
  metrics <- data.frame(
    Model = model_name,
    Accuracy = cm$overall["Accuracy"],
    Sensitivity = cm$byClass["Sensitivity"],
    Specificity = cm$byClass["Specificity"],
    F1_Score = cm$byClass["F1"],
    AUC = auc(roc_obj)
  )
  return(list(metrics = metrics, confusion_matrix = cm$table))
}

# Evaluate Decision Tree
dt_eval <- evaluate_tree_models(factor(dt_pred, levels = c(0, 1)), factor(test_data$y, levels = c(0, 1)), "Decision Tree")

# Evaluate Random Forest
rf_eval <- evaluate_tree_models(factor(rf_pred, levels = c(0, 1)), factor(test_data$y, levels = c(0, 1)), "Random Forest")

# Evaluate XGBoost
xgb_eval <- evaluate_tree_models(xgb_pred_class, factor(test_data$y, levels = c(0, 1)), "XGBoost")

# Combine and Display All Results
all_metrics <- rbind(dt_eval$metrics, rf_eval$metrics, xgb_eval$metrics)
kable(all_metrics, caption = "Model Evaluation Metrics for Tree-Based Models")

print("Tree-based modeling completed successfully.")

cat("\n=== ANALYSIS SUMMARY ===\n")
cat("All four scripts have been completed:\n")
cat("1. Data Cleaning - Processed and cleaned telemarketing data\n")
cat("2. Exploratory Analysis - Generated visualizations and summaries\n")
cat("3. Statistical Models - Built and evaluated GLM, LDA, LASSO models\n")
cat("4. Tree Models - Built and evaluated Decision Tree, Random Forest, XGBoost models\n")
cat("\nData files saved in data/processed/\n")
cat("Ready for professional GitHub repository setup!\n")