# Credit Risk Prediction with C5.0 Decision Trees (R)

Predicts whether a bank loan will default using C5.0 decision trees, then
compares a basic tree, a boosted tree, and a cost-sensitive tree that treats a
missed default as more costly than a false alarm.

## Overview

The script:

1. Loads 1,000 loan applicants (700 repaid, 300 defaulted) with 16 applicant
   and loan characteristics
2. Splits the data into 900 training and 100 test rows (random split, seed 123)
3. Fits a basic C5.0 decision tree and reports variable importance
4. Fits a boosted tree (10 trials) and a cost-sensitive tree (a missed default
   costs 4 times a false alarm)
5. Compares the three models on the test set by accuracy, false negatives
   (defaults predicted as repaid), and false positives

## Project structure

```
.
├── R/
│   └── credit_decision_tree.R     # full analysis script
├── data/
│   ├── credit.csv                 # dataset
│   └── README.md                  # data dictionary and source
├── output/
│   ├── model_comparison.csv       # test-set results for the three models
│   ├── tree_summary.txt           # structure of the basic tree
│   ├── variable_importance.csv    # attribute usage by the basic tree
│   └── variable_importance.png    # chart of the same
├── .gitignore
└── README.md
```

## Getting started

**Requirements:** R (4.0 or later recommended) with the `C50` and `gmodels`
packages.

```r
install.packages(c("C50", "gmodels"))
```

1. Clone the repository:
   ```bash
   git clone https://github.com/<your-username>/credit-risk-decision-tree.git
   cd credit-risk-decision-tree
   ```
2. Run the script from the project root:
   ```r
   source("R/credit_decision_tree.R")
   ```

## Results

Test set of 100 loans (65 repaid, 35 defaulted):

| Model | Accuracy | False negatives | False positives |
|-------|----------|-----------------|-----------------|
| Basic tree | 0.70 | 20 | 10 |
| Boosted tree (10 trials) | 0.70 | 17 | 13 |
| Cost-sensitive tree (FN = 4x) | 0.67 | 7 | 26 |

- The basic tree has 69 leaves and a 11.0% error rate on the training data
  but only 70% accuracy on the test set, a sign of overfitting.
- Boosting changes the error mix slightly but does not improve accuracy here.
- The cost-sensitive tree trades overall accuracy for far fewer missed
  defaults (7 versus 20). Whether that trade is worthwhile depends on the real
  cost of a defaulted loan compared with a rejected good applicant.
- `checking_balance` is the most influential variable, followed by
  `credit_history`, `months_loan_duration`, and `savings_balance`
  (see `output/variable_importance.png`).

## Limitations and possible extensions

- The test set has only 100 loans, so differences of a few cases are within
  noise. Cross-validation would give more reliable estimates.
- The 4x cost factor is an assumption, not an estimate of real lending costs.
- Results depend on the random split. Different seeds give different numbers.
- Compare against logistic regression and ensembles such as random forests
  (see the companion project on tuning and ensemble models).

## Acknowledgements

This analysis is adapted from Chapter 5 of *Machine Learning with R* by
Brett Lantz (Packt Publishing). The dataset is the German credit data from the
UCI Machine Learning Repository (see `data/README.md`).
