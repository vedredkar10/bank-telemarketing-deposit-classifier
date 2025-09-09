# Telemarketing Data Analysis – Predicting Deposit Subscriptions

This project analyzes telemarketing data from a Portuguese bank to **predict whether a customer will subscribe to a long-term deposit**. By exploring customer demographics, campaign data, and economic indicators, we build and compare different models to help improve telemarketing strategies and customer targeting.

The work includes **data cleaning**, **exploratory data analysis (EDA)**, **statistical modeling**, and **tree-based machine learning models**. The final goal is to identify the best model for predicting customer behavior and to extract useful insights for business decision-making.

---

## **Project Overview**

- **Objective:** Predict if a client will subscribe to a term deposit after a marketing campaign.
- **Dataset:** Portuguese bank marketing dataset.
- **Sample Size Used:** 5,000 randomly selected clients for analysis.
- **Target Variable:**
  - `1` → Customer subscribed to a deposit  
  - `0` → Customer did not subscribe

---

## **Steps in the Project**

### **1. Data Cleaning and Preprocessing**
- Removed missing or unknown values (e.g., 116 missing values in `housing` variable).
- Converted categorical variables (`marital`, `contact`, `default`, etc.) into binary or factor formats.
- Created a clean, ready-to-use dataset for analysis.

---

### **2. Exploratory Data Analysis (EDA)**
We explored the data to understand customer patterns and behaviors:
- **Age Distribution:** Most customers are between 25–50 years old.  
- **Campaign Contacts:** Most non-subscribers were contacted only once or twice.  
- **Class Imbalance:** About **85% of customers did not subscribe**, making this a challenging prediction problem.  
- **Correlation Analysis:** Strong relationships found between economic indicators like `emp.var.rate` and `euribor3m`.

---

### **3. Statistical Models**
We built and compared the following models:
- **Logistic Regression** – Baseline statistical model.  
- **Weighted Logistic Regression** – Adjusted for class imbalance.  
- **LDA (Linear Discriminant Analysis)** – More balanced between sensitivity and specificity.  
- **LASSO Regression** – Feature selection and regularization.

**Key Results:**

| Model               | Accuracy | Sensitivity | Specificity |
|---------------------|----------|-------------|-------------|
| Logistic Regression | 89.00%   | 25.44%      | 97.30%      |
| LDA                 | 88.87%   | 46.75%      | 94.36%      |
| LASSO               | 88.73%   | 21.30%      | 97.53%      |

- Logistic Regression and LASSO were best for identifying **non-subscribers**.  
- LDA gave the **most balanced results**, improving the prediction of subscribers.

<img width="589" height="408" alt="Screenshot 2025-09-09 at 9 34 29 PM" src="https://github.com/user-attachments/assets/31138cc6-0be5-4c36-a9a9-5c04d47f3404" />

---

### **4. Tree-Based Machine Learning Models**
We also applied machine learning models to improve performance on the imbalanced dataset:
- **Decision Tree**
- **Random Forest**
- **XGBoost**

**Results:**

| Model          | Accuracy | Sensitivity | Specificity |
|----------------|----------|-------------|-------------|
| Decision Tree  | 89.34%   | 27.21%      | 97.45%      |
| Random Forest  | 89.34%   | 31.36%      | 96.91%      |
| XGBoost        | 89.41%   | 31.36%      | 96.98%      |

- **XGBoost** had the highest overall accuracy and handled class imbalance better than other models.  
- Random Forest identified **top predictors** such as `euribor3m`, `cons.conf.idx`, and `emp.var.rate`.

---

### **5. Key Insights**
- Economic indicators and communication methods are the strongest predictors of deposit subscriptions.
- Middle-aged customers (25–40 years) are slightly more likely to subscribe.
- Campaign efficiency drops significantly after too many contact attempts.
- Models need to focus on **sensitivity** to improve predictions for the minority class (subscribers).

---

## **Repository Structure**
```
│
├── data/ # Dataset files
│ └── bank_marketing.csv
│
├── scripts/ # R scripts for each analysis step
│ ├── 1_data_cleaning.R
│ ├── 2_exploratory_analysis.R
│ ├── 3_statistical_models.R
│ └── 4_tree_models.R
│
├── outputs/
│ ├── figures/ # Plots and visualizations
│ └── reports/ # Final PDF reports
│ └── MAS8502_Project_Report.pdf
│
└── README.md # Project documentation```

```
