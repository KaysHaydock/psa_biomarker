# HPDM182: Statistics in Health Sciences
# Author: KSH
# Created: 01/12/25
# Last Updated: 09/01/26

# ------------------------------------------------------------------------------
# 1. Load libraries and theme
# ------------------------------------------------------------------------------

library(devtools)  # for exeteR theme
library(ggplot2)   # plotting
library(pROC)      # ROC / AUC
library(dplyr)     # data manipulation
library(epiR)      # diagnostic accuracy (sensitivity, specificity etc)


# ------------------------------------------------------------------------------
# 2. Load dataset and inspect structure
# ------------------------------------------------------------------------------

# Import Exeter ggplot theme
source_url("https://raw.githubusercontent.com/hdg204/exeteR/main/ex_theme.R")

# Importing data
data <- read.csv("data/prostate_cancer_data_2025.csv")

# Take a peak at the data
head(data)

#See variable types
str(data)

# View the actual CSV file within R Studio
# View(data)


# ------------------------------------------------------------------------------
# Define analysis dataset: Males with non-missing PSA and diagnosis
# ------------------------------------------------------------------------------

nrow(data)

# Filtering appropriately on N/A PSA results and Males only
data_analysis <- data %>%
  filter(
    Sex == "Male",          
    !is.na(PSA),
    !is.na(Diagnosed)
  )

# Check how many remain and basic breakdown
dim(data_analysis)
table(data_analysis$Sex)
table(data_analysis$Diagnosed)
table(data_analysis$Ethnicity)

# Take a peak at the data
head(data_analysis)

# ------------------------------------------------------------------
# Explicitly set reference levels for factors
# ------------------------------------------------------------------

data_analysis$Ethnicity <- factor(data_analysis$Ethnicity)
data_analysis$Ethnicity <- relevel(data_analysis$Ethnicity, ref = "White")

data_analysis$Family_History <- factor(data_analysis$Family_History)
data_analysis$Family_History <- relevel(data_analysis$Family_History, ref = "No")

data_analysis$Diagnosed <- as.logical(data_analysis$Diagnosed)

# ---------------------------------------------------------------
# 3. Exploratory visualisation (Part 1)
# ---------------------------------------------------------------

# Create folder for plots if it doesn't exist
if (!dir.exists("plots")) dir.create("plots")

# Histogram of raw PSA
hist_psa_raw <- ggplot(data_analysis, aes(x = PSA)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  labs(
    title = "Distribution of raw PSA levels",
    x = "PSA (ng/mL)",
    y = "Count"
  ) + 
  ex_theme

# View the histogram. Warning message reflects N/A PSA in Females
hist_psa_raw

# Save image
ggsave(filename="plots/hist_raw_PSA.png",
       plot = hist_psa_raw, width = 8, height = 4, dpi = 300)

# Create log2(PSA) variable. This is ok as there are no PSA values at 0
data_analysis$log2_PSA <- log2(data_analysis$PSA)

# Histogram of log2(PSA)
hist_psa_log2 <- ggplot(data_analysis, aes(x = log2_PSA)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  labs(
    title = "Distribution of log2 transformed PSA",
    x = "log2(PSA)",
    y = "Count"
  ) +
  ex_theme

# View the histogram
hist_psa_log2

# Save image
ggsave(filename="plots/hist_log2_PSA.png", 
       plot = hist_psa_log2, width = 8, height = 4, dpi = 300)

# Histogram of age
hist_age <- ggplot(data_analysis, aes(x = Age)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  labs(title = "Distribution of Age",
       x = "Age (years)",
       y = "Count") +
  ex_theme

# View the histogram
hist_age

# Save image
ggsave(filename="plots/hist_age.png",
       plot = hist_age, width = 8, height = 4, dpi = 300)

# Histogram of BMI
hist_bmi <- ggplot(data_analysis, aes(x = BMI)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  labs(title = "Distribution of BMI",
       x = "BMI",
       y = "Count") +
  ex_theme

# View the histogram
hist_bmi

# Save image
ggsave(filename="plots/hist_bmi.png",
       plot = hist_bmi, width = 8, height = 4, dpi = 300)

# Histogram of Townsend Deprivation Index
hist_townsend <- ggplot(data_analysis, aes(x = Townsend_Index)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  labs(title = "Distribution of Townsend Index",
       x = "Townsend Index",
       y = "Count") +
  ex_theme

# View the histogram
hist_townsend

# Save image
ggsave(filename="plots/hist_townsend.png",
       plot = hist_townsend, width = 8, height = 4, dpi = 300)




# ------------------------------------------------------------------------------
# PSA distributions in the analysis cohort
# ------------------------------------------------------------------------------

# PSA by diagnosis status 
hist_psa_by_diag <- ggplot(data_analysis, aes(x = PSA)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  facet_wrap(~ Diagnosed) +
  labs(title = "Distribution of PSA by Diagnosis Status",
       x = "PSA level (ng/mL)",
       y = "Count") +
  ex_theme

# View the histogram
hist_psa_by_diag

# Save image
ggsave("plots/hist_PSA_by_diagnosis.png",
       plot = hist_psa_by_diag, width = 8, height = 4, dpi = 300)

# log2(PSA) by ethnicity
hist_log2_by_eth <- ggplot(data_analysis, aes(x = log2_PSA)) +
  geom_histogram(bins = 30, fill = ex_dark_green, color = "white") +
  facet_wrap(~ Ethnicity) +
  labs(title = "Distribution of log2(PSA) by ethnicity (males only)",
       x = "log2(PSA)",
       y = "Count") +
  ex_theme

# View the histogram
hist_log2_by_eth

# Save image
ggsave("plots/hist_log2_PSA_by_ethnicity.png",
       plot = hist_log2_by_eth, width = 8, height = 4, dpi = 300)

# Boxplot log2(PSA) by ethnicity
box_log2_by_eth <- ggplot(data_analysis, aes(x = Ethnicity, y = log2_PSA)) +
  geom_boxplot(fill = ex_highlight_green) +
  labs(
    x = "Ethnicity",
    y = "log2(PSA)",
    title = "Distribution of log2(PSA) by ethnicity"
  ) +
  ex_theme

box_log2_by_eth

# Save image
ggsave("plots/box_log2_PSA_by_ethnicity.png",
       plot = box_log2_by_eth, width = 8, height = 4, dpi = 300)

# Boxplot of age by diagnosis status
box_age_by_diag <- ggplot(data_analysis,
                          aes(x = Diagnosed, y = Age)) +
  geom_boxplot(fill = ex_highlight_green) +
  labs(
    x = "Diagnosis status",
    y = "Age (years)",
    title = "Distribution of age by prostate cancer diagnosis status"
  ) +
  ex_theme

box_age_by_diag

# Save image
ggsave("plots/box_age_by_diagnosis.png",
       plot = box_age_by_diag,
       width = 8,
       height = 4,
       dpi = 300)

# Bar plot of diagnosis frequency
bar_diag <- ggplot(data_analysis, aes(x = Diagnosed)) +
  geom_bar(fill = ex_dark_green) +
  labs(title = "Frequency of prostate cancer diagnosis (males only)",
       x = "Diagnosis status",
       y = "Count") +
  ex_theme

# View the bar chart
bar_diag

# Save image
ggsave("plots/bar_diagnosis.png",
       plot = bar_diag, width = 6, height = 4, dpi = 300)

# ------------------------------------------------------------------------------
# 4. Ethnic PSA comparisons (Part 1)
# ------------------------------------------------------------------------------

# Describing the filtered dataset to give means and sd
table1 <- data_analysis %>%
  summarise(
    N = n(),
    
    `Age, years, mean (SD)` =
      paste0(round(mean(Age), 1), " (", round(sd(Age), 1), ")"),
    
    `BMI, kg/m², mean (SD)` =
      paste0(round(mean(BMI), 1), " (", round(sd(BMI), 1), ")"),
    
    `PSA, ng/mL, median (IQR)` =
      paste0(round(median(PSA), 2), " (", round(IQR(PSA), 2), ")"),
    
    `Diagnosed with prostate cancer, n (%)` =
      paste0(sum(Diagnosed), " (", round(100 * mean(Diagnosed), 1), "%)"),
    
    `Family history of prostate cancer, n (%)` =
      paste0(sum(Family_History == "Yes"), " (",
             round(100 * mean(Family_History == "Yes"), 1), "%)"),
    
    `Smoking status: Never, n (%)` =
      paste0(sum(Smoking_Status == "Never"), " (",
             round(100 * mean(Smoking_Status == "Never"), 1), "%)"),
    
    `Smoking status: Former, n (%)` =
      paste0(sum(Smoking_Status == "Former"), " (",
             round(100 * mean(Smoking_Status == "Former"), 1), "%)"),
    
    `Smoking status: Current, n (%)` =
      paste0(sum(Smoking_Status == "Current"), " (",
             round(100 * mean(Smoking_Status == "Current"), 1), "%)")
  )

table1

# Save the summary table above as a CSV file
write.csv(table1, "plots/data_description.csv", row.names = FALSE)

# Table of n, diagnosis rate, and PSA raw and PSA log summaries by ethnicity
ethnicity_summary <- data_analysis %>%
  group_by(Ethnicity) %>%
  summarise(
    n = n(),
    n_diagnosed     = sum(Diagnosed),
    diagnosis_rate  = mean(Diagnosed),
    median_PSA      = median(PSA),
    IQR_PSA         = IQR(PSA),
    median_log2_PSA = median(log2_PSA),
    IQR_log2_PSA    = IQR(log2_PSA)
  )

# View the summary table
ethnicity_summary

# Save the summary table above as a CSV file
write.csv(ethnicity_summary, "plots/ethnicity_summary.csv", row.names = FALSE)

# Table of n, diagnosis rate, and PSA raw summaries by ethnicity
ethnicity_summary_raw <- data_analysis %>%
  group_by(Ethnicity) %>%
  summarise(
    n = n(),
    n_diagnosed     = sum(Diagnosed),
    diagnosis_rate  = mean(Diagnosed),
    median_PSA      = median(PSA),
    IQR_PSA         = IQR(PSA)
  )

ethnicity_summary_raw


# Kruskal–Wallis test: non-parametric comparison of PSA across ethnic groups
# - Results: Strong evidence that PSA levels vary significantly across ethnicity
kw_psa_eth <- kruskal.test(PSA ~ Ethnicity, data = data_analysis)
kw_psa_eth

# Linear regression of log2(PSA) on ethnicity
# Why? Do baseline PSA levels differ across ethnic groups, and does this persist
# after accounting for age?
lm_eth1 <- lm(log2_PSA ~ Ethnicity, data = data_analysis)

#
summary(lm_eth1)

# Optionally adjust for age
lm_eth2 <- lm(log2_PSA ~ Ethnicity + Age, data = data_analysis)

#
summary(lm_eth2)


# ------------------------------------------------------------------------------
# 5. Logistic Regression Model 1 (PSA only) - Maps to Part 1 of brief
# ------------------------------------------------------------------------------
# This model examines the unadjusted association between PSA and
# prostate cancer diagnosis. 
# Because log2(PSA) represents a doubling of PSA, the model coefficient
# reflects the change in log-odds of diagnosis for each doubling of PSA.
# “Evaluate the use of the PSA test as a predictor of future prostate cancer
# diagnosis using an appropriate regression model.”


# Model 1: Diagnosed ~ log2(PSA) (univariable)
# - Results: log2_PSA = 0.832 and p < 2e-16. 
model1 <- glm(Diagnosed ~ log2_PSA,
              data = data_analysis,
              family = binomial)

# Model 1 summary shows the log-odds coefficient for log2(PSA)
summary(model1)

# Convert the log-odds coefficient into an odds ratio.
# This quantifies how much the odds of diagnosis change for each
# doubling of PSA. Results: 2.30 = Each doubling of PSA multiplies the odds of
# diagnosis by 2.3
or_log2 <- exp(coef(model1)["log2_PSA"])
or_log2

# Compute the 95% confidence interval for the odds ratio.
# This gives the uncertainty around the effect estimate.
# Confidence Intervals of = 2.14 to 2.47
ci_log2 <- exp(confint(model1)["log2_PSA", ])
ci_log2

# Predicted probabilities from Model 1
data_analysis$pred_m1 <- predict(model1, type = "response")

# Compute ROC curve to assess model discrimination.
# AUC quantifies how well PSA alone distinguishes diagnosed vs not diagnosed.
roc_m1 <- roc(data_analysis$Diagnosed, data_analysis$pred_m1)

# Area under the curve: 0.7336
auc(roc_m1)

# Plot the ROC curve
plot(roc_m1, main = "ROC curve: PSA-only model")

# Plot observed diagnosis (0 or 1) against log2(PSA) and overlay the
# fitted logistic curve from Model 1.
plot_m1_psa <- ggplot(data_analysis,
                      aes(x = log2_PSA, y = as.numeric(Diagnosed))) +
  geom_jitter(height = 0.05,
              alpha = 0.25,
              colour = ex_dark_green) +
  stat_smooth(method = "glm",
              method.args = list(family = "binomial"),
              se = TRUE,
              colour = ex_dark_green,
              fill = ex_highlight_green) +
  scale_y_continuous("Probability of diagnosis",
                     limits = c(0, 1)) +
  labs(
    x = "log2(PSA)",
    title = "Model 1: Predicted probability of diagnosis by log2(PSA)"
  ) +
  ex_theme

# View the plot
plot_m1_psa

# Save the plot
ggsave("plots/model1_log2PSA_prob.png",
       plot = plot_m1_psa, width = 8, height = 4, dpi = 300)

# ------------------------------------------------------------------------------
# 5a. Classification performance for Model 1
# ------------------------------------------------------------------------------

# Prevalence of prostate cancer diagnosis in the analysis dataset
prev_diag <- mean(data_analysis$Diagnosed)
prev_diag



# Quick check that lengths match (should all be 4999)
length(data_analysis$Diagnosed)
length(data_analysis$pred_m1)

# Create binary predictions for Model 1 using prevalence as the threshold
data_analysis$predbin_m1 <- data_analysis$pred_m1 > prev_diag
length(data_analysis$predbin_m1)

# Confusion matrix. Rows are predicted values and columns are observed values
conf_m1 <- table(
  predicted = data_analysis$predbin_m1,
  observed  = data_analysis$Diagnosed
)
conf_m1

# Overall accuracy of Model 1
acc_m1 <- mean(data_analysis$predbin_m1 == data_analysis$Diagnosed)
acc_m1

# Reorder rows and columns for epi.tests
# First row and column must correspond to "disease present"
conf_m1_epi <- conf_m1[c(2, 1), c(2, 1)]

# Diagnostic accuracy statistics for Model 1
epi.tests(conf_m1_epi)





# ------------------------------------------------------------------------------
# 6. Logistic Regression Model 2 (PSA + age + ethnicity)- Maps to Part 2 of brief
# ------------------------------------------------------------------------------
# This multivariable model extends Model 1 by adjusting for two
# important covariates: age and ethnicity.
# Including these variables allows us to:
#   - account for potential confounding
#   - assess whether PSA remains associated with diagnosis after
#     adjustment
#   - estimate the independent effects of age and ethnicity on
#     prostate cancer diagnosis.

# Model 2: Diagnosed ~ log2(PSA) + age + ethnicity (multivariable)
model2 <- glm(Diagnosed ~ log2_PSA + Age + Ethnicity,
              data = data_analysis,
              family = binomial)

summary(model2)

# Convert model coefficients into odds ratios for easier interpretation.
# For log2_PSA, the odds ratio represents the change in odds of diagnosis
# for each doubling of PSA. For age, it represents the change per additional
# year. For ethnicity, it represents the change relative to the reference group.
or_m2 <- exp(coef(model2))
or_m2

# Compute 95% confidence intervals for the odds ratios.
# These intervals show the uncertainty around each effect estimate.
ci_m2 <- exp(confint(model2))
ci_m2

# Predicted probabilities and AUC
data_analysis$pred_m2 <- predict(model2, type = "response")

# ROC curve for the multivariable model.
# Higher AUC than Model 1 indicates improved discrimination. 
roc_m2 <- roc(data_analysis$Diagnosed, data_analysis$pred_m2)

# Results: Area under the curve: 0.8281
auc(roc_m2)

# Plot the ROC curve.
plot(roc_m2, main = "ROC curve: PSA + age + ethnicity model")

# ------------------------------------------------------------------------------
# 6a. Classification performance for Model 2
# ------------------------------------------------------------------------------

# Binary predictions for Model 2 using the same threshold
data_analysis$predbin_m2 <- data_analysis$pred_m2 > prev_diag

# Confusion matrix
conf_m2 <- table(
  predicted = data_analysis$predbin_m2,
  observed  = data_analysis$Diagnosed
)
conf_m2

# Overall accuracy of Model 2
acc_m2 <- mean(data_analysis$predbin_m2 == data_analysis$Diagnosed)
acc_m2

# Reorder for epi.tests
conf_m2_epi <- conf_m2[c(2, 1), c(2, 1)]

# Diagnostic accuracy statistics for Model 2
epi.tests(conf_m2_epi)


# ------------------------------------------------------------------------------
# 7. ROC comparison: Model 1 vs Model 2
# ------------------------------------------------------------------------------

# Plot ROC curves on the same axes
plot(roc_m1,
     col = ex_dark_green,
     lwd = 2,
     main = "ROC curves: PSA only vs PSA + age + ethnicity")
plot(roc_m2,
     col = ex_highlight_green,
     lwd = 2,
     add = TRUE)

legend("bottomright",
       legend = c(
         paste0("Model 1 PSA only: AUC = ", round(auc(roc_m1), 3)),
         paste0("Model 2 PSA + age + ethnicity: AUC = ", round(auc(roc_m2), 3))
       ),
       col = c(ex_dark_green, ex_highlight_green),
       lwd = 2,
       bty = "n")

# ------------------------------------------------------------------------------
# 8. Logistic Regression Model 3 (PSA * ethnicity interaction) - Maps to Part 3 of brief
# ------------------------------------------------------------------------------
# This model tests whether the association between PSA and prostate
# cancer diagnosis differs by ethnicity.
# 
# I include:
#   - main effects for log2(PSA), age and ethnicity
#   - interaction terms between log2(PSA) and ethnicity
# 
# Ethnicity is a factor. The reference group is the baseline level
# in Ethnicity (as set in the data). The coefficient for log2_PSA
# represents the PSA effect in that reference group. Interaction
# terms show how the PSA effect differs in other groups.
# “explore other possible moderators of the relationship between PSA screening
# and prostate cancer diagnosis… performance across different populations.”

# Model 3: Diagnosed ~ log2(PSA) * Ethnicity + Age
model3 <- glm(
  Diagnosed ~ log2_PSA * Ethnicity + Age,
  data   = data_analysis,
  family = binomial
)

# Model 3 summary shows:
#   - log2_PSA effect in the reference ethnicity
#   - main effects of each ethnicity
#   - interaction terms log2_PSA:Ethnicity...
#   - age effect
summary(model3)


# ------------------------------------------------------------------------------
# 8a. Odds ratios and 95% CIs for Model 3
# ------------------------------------------------------------------------------
# Convert all model coefficients to odds ratios for interpretation.
# This includes main effects and interaction terms.

or_m3 <- exp(coef(model3))
or_m3

# 95 percent confidence intervals on the odds ratio scale
ci_m3 <- exp(confint(model3))
ci_m3


# ------------------------------------------------------------------------------
# 8b. Ethnicity specific PSA effects (optional helper)
# ------------------------------------------------------------------------------
# The coefficient for log2_PSA gives the PSA effect (per doubling)
# in the reference ethnicity group.
# For any other ethnicity, the PSA effect is:
#   log2_PSA coefficient + interaction coefficient

# PSA effect in the reference ethnicity (White)
beta_PSA_ref <- coef(model3)["log2_PSA"]
or_PSA_ref   <- exp(beta_PSA_ref)

# PSA effect in East Asian vs reference
beta_PSA_EAsian <- coef(model3)["log2_PSA"] +
  coef(model3)["log2_PSA:EthnicityEast Asian"]
or_PSA_EAsian   <- exp(beta_PSA_EAsian)

# PSA effect in Other vs reference
beta_PSA_Other <- coef(model3)["log2_PSA"] +
  coef(model3)["log2_PSA:EthnicityOther"]
or_PSA_Other   <- exp(beta_PSA_Other)

# PSA effect in South Asian vs reference
beta_PSA_SAsian <- coef(model3)["log2_PSA"] +
  coef(model3)["log2_PSA:EthnicitySouth Asian"]
or_PSA_SAsian   <- exp(beta_PSA_SAsian)

# PSA effect in black vs reference
beta_PSA_Black <- coef(model3)["log2_PSA"] +
  coef(model3)["log2_PSA:EthnicityBlack"]
or_PSA_Black   <- exp(beta_PSA_Black)

# Inspect ethnicity specific PSA odds ratios
or_PSA_ref
or_PSA_EAsian
or_PSA_Other
or_PSA_SAsian
or_PSA_Black


# ------------------------------------------------------------------------------
# 8c. Predicted probabilities and AUC for Model 3
# ------------------------------------------------------------------------------
# Generate predicted probabilities from Model 3 and compute ROC AUC.
# This lets us compare discrimination with Models 1 and 2.

data_analysis$pred_m3 <- predict(model3, type = "response")

roc_m3 <- roc(data_analysis$Diagnosed, data_analysis$pred_m3)

# Area under the curve for Model 3
auc(roc_m3)


# ------------------------------------------------------------------------------
# 8d. Classification performance for Model 3 (optional)
# ------------------------------------------------------------------------------
# Repeating the prevalence based threshold approach so that
# Model 3 can be compared on the same scale as Models 1 and 2.
# This section is mainly for the appendix and not all of it
# needs to appear in my main report.

# Binary predictions using the same prevalence threshold
data_analysis$predbin_m3 <- data_analysis$pred_m3 > prev_diag

# Confusion matrix
conf_m3 <- table(
  predicted = data_analysis$predbin_m3,
  observed  = data_analysis$Diagnosed
)
conf_m3

# Overall accuracy of Model 3
acc_m3 <- mean(data_analysis$predbin_m3 == data_analysis$Diagnosed)
acc_m3

# Reorder for epi.tests (first row and column = disease present)
conf_m3_epi <- conf_m3[c(2, 1), c(2, 1)]

# Diagnostic accuracy statistics for Model 3
epi.tests(conf_m3_epi)


# ------------------------------------------------------------------------------
# 9. ROC comparison: Models 1, 2 and 3
# ------------------------------------------------------------------------------

# Build data frames from pROC objects
roc_df_m1 <- data.frame(
  fpr   = 1 - roc_m1$specificities,   # false positive rate
  tpr   = roc_m1$sensitivities,       # true positive rate
  model = "Model 1: PSA only"
)

roc_df_m2 <- data.frame(
  fpr   = 1 - roc_m2$specificities,
  tpr   = roc_m2$sensitivities,
  model = "Model 2: PSA + age + ethnicity"
)

roc_df_m3 <- data.frame(
  fpr   = 1 - roc_m3$specificities,
  tpr   = roc_m3$sensitivities,
  model = "Model 3: PSA * ethnicity + age"
)

roc_df_all <- bind_rows(roc_df_m1, roc_df_m2, roc_df_m3)

# Combined ROC plot
gg_roc_all <- ggplot(roc_df_all,
                     aes(x = fpr, y = tpr, colour = model)) +
  geom_line(size = 1.1) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
  scale_colour_manual(
    values = c(
      "Model 1: PSA only"                 = ex_deep_green,
      "Model 2: PSA + age + ethnicity"    = ex_rich_green,
      "Model 3: PSA * ethnicity + age"    = ex_dark_green
    )
  ) +
  labs(
    title = "ROC curves for PSA based models",
    x = "False positive rate",
    y = "Sensitivity"
  ) +
  ex_theme +
  theme(legend.position = "bottom")

gg_roc_all

ggsave("plots/roc_all_models_exeter_theme.png",
       plot = gg_roc_all, width = 10, height = 5, dpi = 300)



# ------------------------------------------------------------------------------
# Sensitivity Analysis Logistic Regression Model 3b (PSA × Family history)
# ------------------------------------------------------------------------------

model3_fh <- glm(
  Diagnosed ~ log2_PSA * Family_History + Age + Ethnicity,
  data   = data_analysis,
  family = binomial
)

summary(model3_fh)


# PSA OR per doubling (Family_History = No)
or_m3b <- exp(coef(model3_fh)["log2_PSA"])
ci_m3b <- exp(confint(model3_fh)["log2_PSA", ])

or_m3b
ci_m3b

# PSA OR per doubling in FH = No (reference)
beta_psa_no <- coef(model3_fh)["log2_PSA"]
or_psa_no <- exp(beta_psa_no)

# PSA OR per doubling in FH = Yes (main + interaction)
beta_psa_yes <- coef(model3_fh)["log2_PSA"] + coef(model3_fh)["log2_PSA:Family_HistoryYes"]
or_psa_yes <- exp(beta_psa_yes)

or_psa_no
or_psa_yes

# Predicted probabilities
data_analysis$pred_m3b <- predict(model3_fh, type = "response")

# AUC
roc_m3b <- roc(data_analysis$Diagnosed, data_analysis$pred_m3b)
auc(roc_m3b)

# Sensitivity/specificity at prevalence threshold
data_analysis$predbin_m3b <- data_analysis$pred_m3b > prev_diag
conf_m3b <- table(predicted = data_analysis$predbin_m3b,
                  observed  = data_analysis$Diagnosed)

conf_m3b_epi <- conf_m3b[c(2, 1), c(2, 1)]
epi.tests(conf_m3b_epi)

--------------------------------------------------------------------------------
######### ADDITIONAL INVESTIGATIONS
# Men with cancer were older and had higher PSA values on average than those 
# without cancer.
--------------------------------------------------------------------------------

# Age by diagnosis
ggplot(data_analysis,
       aes(x = Diagnosed, y = Age)) +
  geom_boxplot(fill = ex_highlight_green) +
  labs(
    title = "Age distribution by diagnosis status",
    x = "Diagnosis status",
    y = "Age (years)"
  ) +
  ex_theme


data_analysis %>%
  group_by(Diagnosed) %>%
  summarise(
    n = n(),
    mean_age = mean(Age),
    sd_age   = sd(Age),
    median_PSA = median(PSA),
    IQR_PSA    = IQR(PSA)
  )

data_analysis_TST <- data_analysis %>%
  mutate(
    age_band = cut(
      Age,
      breaks = c(40, 59, 69, 79, 99),
      right = TRUE,
      include.lowest = TRUE,
      labels = c("40–59", "60–69", "70–79", "80+")
    )
  )

eth_age_diag <- data_analysis_TST %>%
  group_by(Ethnicity, age_band) %>%
  summarise(
    n = n(),
    diagnosis_rate = mean(Diagnosed)
  )

eth_age_diag

age_eth_diag <- ggplot(eth_age_diag,
       aes(x = age_band, y = diagnosis_rate, group = Ethnicity, colour = Ethnicity)) +
  geom_line() +
  geom_point() +
  labs(
    title = "Diagnosis rate by age band and ethnicity",
    x = "Age band (years)",
    y = "Diagnosis proportion"
  ) +
  ex_theme

# View the plot
age_eth_diag

# Save the plot
ggsave("plots/age_eth_diag.png",
       plot = age_eth_diag, width = 8, height = 4, dpi = 300)


# Cross tab
table(data_analysis$Family_History, data_analysis$Diagnosed)

# Diagnosis proportion by family history
fh_summary <- data_analysis %>%
  group_by(Family_History) %>%
  summarise(
    n = n(),
    diagnosis_rate = mean(Diagnosed)
  )

fh_summary

# Plot
ggplot(fh_summary,
       aes(x = Family_History, y = diagnosis_rate)) +
  geom_col(fill = ex_dark_green) +
  labs(
    title = "Diagnosis proportion by family history",
    x = "Family history of prostate cancer",
    y = "Diagnosis proportion"
  ) +
  ex_theme

