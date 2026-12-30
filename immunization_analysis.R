# ==============================================================================
# Project: Factors Influencing Low Immunization Coverage Among Children Aged 12–23 Months in Kenya Using KDHS Data
# Author:  Jackline Jemutai
# Data:    2022 Kenya DHS Birth Recode (KEBR8CFL.DTA)
#
# NOTE ON DATA PRIVACY & REPRODUCIBILITY:
# In compliance with The DHS Program terms of use, the raw dataset (KEBR8CFL.DTA)
# is NOT included in this repository. To reproduce this analysis:
#   1. Request and download KEBR8CFL.DTA from https://dhsprogram.com
#   2. Place KEBR8CFL.DTA in the same folder as this script (your working directory).
#   3. Run this script in RStudio.
# ==============================================================================

# 1. Load libraries
library(tidyverse)
library(haven)
library(gtsummary)
library(table1)
library(labelled)

# 2. Load the KDHS 2022 Birth Recode (BR) dataset
# (Ensure KEBR8CFL.DTA is in your current working directory)
immune_raw <- read_dta("KEBR8CFL.DTA")

# 3. Select variables, include bidx and survey design weights, and filter FIRST (while numeric)
immune_clean <- immune_raw |>
  select(
    caseid, bidx,            # Unique child identifier (mother ID + birth index)
    v005, v021, v023,        # Survey weight, PSU/cluster, and strata
    b5, b19, hw1,            # b5 = alive, b19 = age in months (DHS-8 standard), hw1 = age at measurement
    b4, v024,                # Child sex, County/Region
    h2, h4, h6, h8, h9,      # Core vaccines (BCG, Polio, DPT/Penta, Measles)
    h51, h52, h53,           # Pentavalent / additional vaccine doses
    v012, v106, v155, v190a, # Maternal age, education, literacy, wealth index
    v102, v467d, v130, v131, # Residence, distance to facility, religion, ethnicity
    v447a                    # Maternal age
  ) |>
  # Keep living children aged 12–23 months
  filter(b5 == 1, b19 >= 12 & b19 <= 23) |>
  # Create a guaranteed unique child ID and convert DHS weight
  mutate(
    child_id = paste0(caseid, "_", bidx),
    wt = v005 / 1000000
  )

# 4. Check for duplicates on the new unique ID (should be 0)
sum(duplicated(immune_clean$child_id))

# 5. Convert labelled variables to factors AFTER filtering numeric columns
immune_analysis2 <- immune_clean |>
  mutate(across(
    where(haven::is.labelled) & !any_of(c("b19", "hw1", "v012", "v447a", "v005", "bidx")),
    haven::as_factor
  ))

# 6. Check missing values per column BEFORE recoding
colSums(is.na(immune_analysis2))

# ==============================================================================
# 7. CLASSIFY IMMUNIZATION STATUS (OUTCOME)
# ==============================================================================
vaccine_vars <- c("h2", "h4", "h6", "h8", "h9", "h51", "h52", "h53")

immune_analysis2 <- immune_analysis2 |>
  rowwise() |>
  mutate(
    immunizationstatus = case_when(
      any(c_across(all_of(vaccine_vars)) %in% c("no", "i don't know", "don't know")) ~ "no",
      all(c_across(all_of(vaccine_vars)) %in% c(
        "reported by mother",
        "vaccination marked on card",
        "vaccination date on card"
      )) ~ "yes",
      TRUE ~ "no"
    )
  ) |>
  ungroup() |>
  # Reference (0) FIRST and Event (1 = Incomplete/Low) SECOND
  # so glm() predicts the probability of LOW/INCOMPLETE immunization
  mutate(
    immunizationidicate = factor(
      ifelse(immunizationstatus == "no", 1, 0),
      levels = c(0, 1),
      labels = c("Fully Immunized", "Incomplete/Low")
    )
  )

# Check counts
table(immune_analysis2$immunizationidicate, useNA = "ifany")

# ==============================================================================
# 8. RECODE PREDICTOR VARIABLES (GEOGRAPHIC, CULTURAL & MATERNAL)
# ==============================================================================
immune_analysis2 <- immune_analysis2 |>
  mutate(
    # Maternal Education (v106)
    education_new = factor(
      case_when(
        v106 %in% c("no education", "primary") ~ 1,
        v106 %in% c("secondary", "higher") ~ 0
      ),
      levels = c(0, 1),
      labels = c("Secondary & Above", "Primary & Below")
    ),
    
    # Maternal Age (v447a)
    Age = factor(
      case_when(
        v447a <= 20 ~ 1,
        v447a > 20  ~ 0
      ),
      levels = c(0, 1),
      labels = c("Above 20 yrs", "Below 20 yrs")
    ),
    
    # Household Wealth Index (v190a)
    wealth_new = factor(
      case_when(
        v190a %in% c("poorest", "poorer", "middle") ~ 1,
        v190a %in% c("richer", "richest") ~ 0
      ),
      levels = c(0, 1),
      labels = c("Higher Wealth", "Lower/Middle Wealth")
    ),
    
    # Geographic: Distance to Health Facility (v467d)
    distance1234 = factor(
      case_when(
        v467d == "big problem" ~ 1,
        v467d == "not a big problem" ~ 0
      ),
      levels = c(0, 1),
      labels = c("Not a problem", "A big problem")
    ),
    
    # Maternal Literacy (v155)
    literacy_1 = factor(
      case_when(
        v155 %in% c("cannot read at all", "able to read only parts of sentence") ~ 1,
        v155 == "able to read whole sentence" ~ 0
      ),
      levels = c(0, 1),
      labels = c("Able to read", "Cannot read/partial")
    ),
    
    # Geographic: Residence (v102)
    residence_1 = factor(
      case_when(
        v102 == "rural" ~ 1,
        v102 == "urban" ~ 0
      ),
      levels = c(0, 1),
      labels = c("Urban", "Rural")
    )
  )

# Assign display labels for tables
var_label(immune_analysis2) <- list(
  Age           = "Maternal Age",
  distance1234  = "Distance to Facility",
  education_new = "Maternal Education",
  wealth_new    = "Wealth Index",
  literacy_1    = "Maternal Literacy",
  residence_1   = "Residence",
  v130          = "Religion",
  v131          = "Ethnicity",
  b4            = "Child Sex"
)

# ==============================================================================
# 9. DESCRIPTIVE TABLES (GTSUMMARY)
# ==============================================================================
table1_gt <- immune_analysis2 |>
  select(
    immunizationidicate, Age, distance1234, education_new,
    wealth_new, residence_1, literacy_1, v130, v131
  ) |>
  tbl_summary(by = immunizationidicate, missing = "no", percent = "row") |>
  add_overall() |>
  add_p(
    test = list(all_categorical() ~ "fisher.test"),
    test.args = list(all_tests("fisher.test") ~ list(simulate.p.value = TRUE))
  ) |>
  modify_header(label ~ "**Factor**") |>
  modify_spanning_header(c("stat_1", "stat_2") ~ "**Immunization Status**") |>
  bold_labels() |>
  modify_caption("**Table 1: Maternal, Geographic & Cultural Factors by Immunization Status**")

table1_gt

# ==============================================================================
# 10. LOGISTIC REGRESSION MODELS (Predicting Incomplete/Low Immunization)
# ==============================================================================
# Model 1: Maternal & Geographic factors
Model_mat_geo <- glm(
  immunizationidicate ~ Age + education_new + wealth_new + distance1234 + literacy_1 + residence_1,
  family = binomial(link = "logit"),
  data = immune_analysis2
)
summary(Model_mat_geo)

# Clean Odds Ratio table using gtsummary
tbl_regression(Model_mat_geo, exponentiate = TRUE) |>
  bold_p()

# Model 2: Cultural factors (Religion & Ethnicity)
Model_cultural <- glm(
  immunizationidicate ~ v130 + v131,
  family = binomial(link = "logit"),
  data = immune_analysis2
)
summary(Model_cultural)

# ==============================================================================
# 11. VISUALIZATIONS (PIE CHART & ODDS RATIO FOREST PLOT)
# ==============================================================================
# Save Pie Chart
png("immunization_pie_chart.png", width = 800, height = 600, res = 120)

status_counts <- table(immune_analysis2$immunizationidicate)
percentages   <- round(prop.table(status_counts) * 100, 1)

pie(
  status_counts,
  labels = paste0(names(status_counts), "\n", percentages, "% (n=", status_counts, ")"),
  col    = c("#1f497d", "#843c3c"),
  border = "white",
  main   = "Immunization Status (Children 12–23 Months, KDHS 2022)"
)

dev.off()

# Save Odds Ratio Forest Plot for Model_mat_geo
odds_ratios    <- exp(coef(Model_mat_geo))
conf_intervals <- exp(confint(Model_mat_geo))

plot_data <- data.frame(
  Factor     = names(odds_ratios)[-1],
  Odds_Ratio = odds_ratios[-1],
  CI_Lower   = conf_intervals[-1, 1],
  CI_Upper   = conf_intervals[-1, 2]
)

ggplot(plot_data, aes(x = reorder(Factor, Odds_Ratio), y = Odds_Ratio)) +
  geom_point(size = 3, color = "#843c3c") +
  geom_errorbar(aes(ymin = CI_Lower, ymax = CI_Upper), width = 0.2, color = "#1f497d") +
  geom_hline(yintercept = 1, linetype = "dashed", color = "gray40") +
  coord_flip() +
  labs(
    title = "Odds Ratios for Incomplete/Low Immunization",
    x     = "Factor",
    y     = "Adjusted Odds Ratio (95% CI)"
  ) +
  theme_minimal()

ggsave("odds_ratio_plot.png", width = 8, height = 5, dpi = 300)
