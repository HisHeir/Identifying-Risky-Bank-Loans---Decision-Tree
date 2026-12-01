# ==============================================================================
# Identifying risky bank loans with C5.0 decision trees
# ==============================================================================
# Purpose  : Predict loan default from applicant and loan characteristics, and
#            compare a basic decision tree, a boosted tree, and a cost-sensitive
#            tree that penalizes missed defaults more heavily.
# Input    : data/credit.csv  (see data/README.md)
# Outputs  : output/model_comparison.csv, output/tree_summary.txt,
#            output/variable_importance.csv, output/variable_importance.png
# Run from : the project root (open the folder as an RStudio project, or
#            setwd() to it before sourcing this script)
# Packages : C50, gmodels  (install.packages(c("C50", "gmodels")))
# Based on : Lantz, B. "Machine Learning with R", Chapter 5 (Packt),
#            adapted and reorganized for this repository.
# ==============================================================================

library(C50)
if (!requireNamespace("gmodels", quietly = TRUE)) {
  stop("Package 'gmodels' is required. Install it with install.packages('gmodels').")
}

# ---- 1. Load and explore the data --------------------------------------------
data_path <- file.path("data", "credit.csv")
if (!file.exists(data_path)) {
  stop("Data file not found at '", data_path, "'. See data/README.md.")
}
dir.create("output", showWarnings = FALSE)

# stringsAsFactors = TRUE so categorical columns, including the outcome
# `default`, are factors (required by C5.0)
credit <- read.csv(data_path, stringsAsFactors = TRUE)
str(credit)

# Two applicant characteristics
table(credit$checking_balance)
table(credit$savings_balance)

# Two loan characteristics
summary(credit$months_loan_duration)
summary(credit$amount)

# Outcome
table(credit$default)

# ---- 2. Split into training and test sets ------------------------------------
# 900 random rows for training, 100 for testing
set.seed(123)
train_sample <- sample(nrow(credit), 900)

credit_train <- credit[train_sample, ]
credit_test  <- credit[-train_sample, ]

# Check that the class balance is similar in both sets
prop.table(table(credit_train$default))
prop.table(table(credit_test$default))

# Predictors are every column except the outcome
predictors <- names(credit_train) != "default"

# ---- 3. Train a basic decision tree ------------------------------------------
credit_model <- C5.0(credit_train[, predictors], credit_train$default)
credit_model

# Detailed tree structure and training error
summary(credit_model)
writeLines(capture.output(summary(credit_model)),
           file.path("output", "tree_summary.txt"))

# Which variables does the tree rely on? (percent of training cases whose
# classification depends on each variable)
importance <- C5imp(credit_model)
print(importance)
write.csv(importance, file.path("output", "variable_importance.csv"))

# Bar chart of variable importance (the full tree has ~70 leaves, too large to
# plot legibly; see output/tree_summary.txt for its structure)
imp_sorted <- importance[order(importance$Overall), , drop = FALSE]
png(file.path("output", "variable_importance.png"), width = 1400, height = 1000, res = 200)
par(mar = c(4, 11, 3, 1))
barplot(imp_sorted$Overall, names.arg = rownames(imp_sorted), horiz = TRUE,
        las = 1, cex.names = 0.8, col = "steelblue",
        xlab = "Attribute usage (%)", main = "Variable importance (C5.0 tree)")
dev.off()

# ---- 4. Evaluate on the test set ---------------------------------------------
# Helper that prints a confusion matrix and returns summary metrics.
# A "false negative" is an actual default predicted as non-default, which is
# the costly mistake for a lender.
evaluate_model <- function(model, label) {
  pred <- predict(model, credit_test)
  gmodels::CrossTable(credit_test$default, pred,
                      prop.chisq = FALSE, prop.c = FALSE, prop.r = FALSE,
                      dnn = c("actual default", "predicted default"))
  actual <- as.character(credit_test$default)
  predicted <- as.character(pred)
  data.frame(
    model           = label,
    accuracy        = mean(predicted == actual),
    false_negatives = sum(actual == "yes" & predicted == "no"),
    false_positives = sum(actual == "no" & predicted == "yes")
  )
}

results <- evaluate_model(credit_model, "Basic tree")

# ---- 5. Improve the model ----------------------------------------------------
## 5a. Boosting: combine 10 trees
credit_boost10 <- C5.0(credit_train[, predictors], credit_train$default,
                       trials = 10)
credit_boost10
summary(credit_boost10)
results <- rbind(results, evaluate_model(credit_boost10, "Boosted tree (10 trials)"))

## 5b. Cost-sensitive tree: a missed default (predicting "no" when the loan
## defaults) is treated as 4 times worse than a false alarm.
# Rows are predicted classes, columns are actual classes
matrix_dimensions <- list(c("no", "yes"), c("no", "yes"))
names(matrix_dimensions) <- c("predicted", "actual")

error_cost <- matrix(c(0, 1, 4, 0), nrow = 2, dimnames = matrix_dimensions)
error_cost

credit_cost <- C5.0(credit_train[, predictors], credit_train$default,
                    costs = error_cost)
results <- rbind(results, evaluate_model(credit_cost, "Cost-sensitive tree (FN = 4x)"))

# ---- 6. Compare models -------------------------------------------------------
results$accuracy <- round(results$accuracy, 3)
print(results)
write.csv(results, file.path("output", "model_comparison.csv"), row.names = FALSE)
