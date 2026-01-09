# HPDM182 Assignment 2: PSA as a Biomarker for Prostate Cancer Diagnosis

This repository contains an R workflow for analysing the effectiveness of prostate-specific antigen (PSA) as a biomarker for prostate cancer diagnosis using a provided synthetic clinical dataset. The analysis focuses on (1) descriptive comparisons across ethnic groups, (2) regression modelling of PSA as a predictor of diagnosis with performance metrics, and (3) assessment of effect modification (moderation) by ethnicity, with a sensitivity analysis including family history.

## Project overview

The analysis follows the HPDM182 Assignment 2 brief and uses:
- Exploratory data visualisation (PSA, log2(PSA), age, BMI, Townsend index)
- Ethnicity-stratified descriptive summaries and statistical comparison
- Linear & Logistic regression models with ROC/AUC assessment
- Classification metrics at a prevalence-based threshold
- Interaction modelling to assess whether PSA associations differ by ethnicity
- Sensitivity analysis testing PSA × family history interaction

## Dataset

Input file:
- `data/prostate_cancer_data_2025.csv` (synthetic dataset)

Key variables used:
- PSA (ng/mL), Diagnosed (TRUE/FALSE), Age, Ethnicity
- Family_History (Yes/No)

Analysis cohort definition:
- Restricted 10,000 dataset to males with non-missing PSA and known diagnosis status  
- Final analysis dataset: **n = 4,999**

Ethnicity counts in analysis cohort:
- White: 3,024  
- Black: 968  
- East Asian: 490  
- South Asian: 272  
- Other: 245  

Diagnosis prevalence in analysis cohort:
- Diagnosed TRUE: 1,216 (24.3%)  
- Diagnosed FALSE: 3,783 (75.7%)

## Methods summary

### Pre-processing
- Filtered to males only, non-missing PSA, non-missing Diagnosed
- Created `log2_PSA = log2(PSA)` to reduce skew and interpret effects per PSA doubling
- Set reference categories:
  - Ethnicity reference: White
  - Family_History reference: No

### Part 1: Descriptive and ethnicity comparisons
- Plots:
  - Histograms: raw PSA, log2(PSA), age, BMI, Townsend index
  - PSA by diagnosis (faceted)
  - log2(PSA) by ethnicity
  - Boxplots: log2(PSA) by ethnicity, age by diagnosis
- Ethnicity summary table exported to CSV:
  - n, diagnosis rate, median PSA and IQR, median log2(PSA) and IQR
- Kruskal–Wallis test for PSA differences by ethnicity

### Part 2: Logistic regression and model performance
Models:
1. **Model 1:** `Diagnosed ~ log2_PSA`
2. **Model 2:** `Diagnosed ~ log2_PSA + Age + Ethnicity`

Performance:
- ROC curves and AUC using `pROC`
- Classification metrics at prevalence threshold using `epiR::epi.tests`

### Part 3: Effect modification and sensitivity analysis
3. **Model 3:** `Diagnosed ~ log2_PSA * Ethnicity + Age`
- Ethnicity-specific PSA odds ratios per PSA doubling derived from main + interaction terms

Sensitivity model:
- **Model 3b:** `Diagnosed ~ log2_PSA * Family_History + Age + Ethnicity`

## Key results (from console output)

### Ethnicity differences in PSA
- Kruskal–Wallis test (PSA by ethnicity):  
  **χ² = 416.5, df = 4, p < 2.2e-16**

### Model 1 (PSA only)
- Odds ratio per PSA doubling: **2.30**  
  95% CI: **2.14 to 2.47**
- AUC: **0.7336**
- Prevalence-threshold classification:
  - Sensitivity: **0.68**
  - Specificity: **0.67**
  - Accuracy: **0.67**

### Model 2 (PSA + age + ethnicity)
- AUC: **0.8281**
- PSA OR per doubling: **2.13** (approx, from exp(coef))
- Age OR per year: **1.077**
- Black vs White adjusted OR: **1.54** (95% CI 1.27 to 1.86)
- Prevalence-threshold classification:
  - Sensitivity: **0.77**
  - Specificity: **0.72**
  - Accuracy: **0.74**

### Model 3 (PSA × ethnicity + age)
- AUC: **0.832**
- PSA OR per doubling (ethnicity-specific):
  - White: **2.62**
  - Black: **1.39**
  - East Asian: **2.34**
  - South Asian: **2.34**
  - Other: **1.90**
- Prevalence-threshold classification accuracy: **0.74**

### Sensitivity model (PSA × family history + age + ethnicity)
- Family history main effect significant:
  - Family_HistoryYes coefficient p = 0.006
- PSA × family history interaction not significant:
  - p = 0.691
- AUC: **0.8294**

## Outputs

Figures are written to the `plots/` directory (created automatically if missing), including:
- `hist_raw_PSA.png`
- `hist_log2_PSA.png`
- `hist_age.png`
- `hist_bmi.png`
- `hist_townsend.png`
- `hist_PSA_by_diagnosis.png`
- `hist_log2_PSA_by_ethnicity.png`
- `box_log2_PSA_by_ethnicity.png`
- `box_age_by_diagnosis.png`
- `bar_diagnosis.png`
- `model1_log2PSA_prob.png`
- `roc_all_models_exeter_theme.png`

Tables:
- `plots/ethnicity_summary.csv`

## Requirements

R version used:
- R 4.5.1 (2025-06-13)

Packages used:
- devtools (for Exeter ggplot theme import)
- ggplot2
- dplyr
- pROC
- epiR


Theme:
- Exeter ggplot theme sourced from:
  - `https://raw.githubusercontent.com/hdg204/exeteR/main/ex_theme.R`
  - SHA-1: `4cde8b3376a49dae74de974ae8820f4bc98e41e5`


The script will generate plots and summary outputs in the `plots/` folder.

## Author
Kayleigh Haydock  

