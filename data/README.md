# Data

`credit.csv` contains 1,000 loan applicants from a German credit dataset
(700 repaid, 300 defaulted). The task is to predict `default` (`yes`/`no`).
There are no missing values.

| Column | Type | Description |
|--------|------|-------------|
| `checking_balance` | categorical | Checking account balance bracket (DM) |
| `months_loan_duration` | numeric | Loan duration in months |
| `credit_history` | categorical | Prior credit history |
| `purpose` | categorical | Purpose of the loan |
| `amount` | numeric | Credit amount |
| `savings_balance` | categorical | Savings account balance bracket (DM) |
| `employment_duration` | categorical | Time in current employment |
| `percent_of_income` | numeric | Installment rate as a percentage of income |
| `years_at_residence` | numeric | Years at current residence |
| `age` | numeric | Age in years |
| `other_credit` | categorical | Other installment plans |
| `housing` | categorical | Housing status |
| `existing_loans_count` | numeric | Number of existing credits at this bank |
| `job` | categorical | Job category |
| `dependents` | numeric | Number of dependents |
| `phone` | categorical | Has a registered phone (`yes`/`no`) |
| `default` | categorical | Outcome: loan defaulted (`yes`/`no`) |

**Source:** Hofmann, H. (1994). *Statlog (German Credit Data)*. UCI Machine
Learning Repository. This copy is the version distributed with *Machine
Learning with R* by Brett Lantz (Packt Publishing), which uses cleaned and
relabelled columns.
