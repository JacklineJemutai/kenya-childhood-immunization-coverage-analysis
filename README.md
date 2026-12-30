# kenya-childhood-immunization-coverage-analysis
Statistical analysis of maternal, geographic and cultural factors associated with childhood immunization coverage in Kenya using KDHS data.

# Factors Influencing Low Immunization Coverage Among Children Aged 12–23 Months in Kenya Using KDHS Data

## Project Overview

Childhood immunization is one of the most important public health interventions for preventing infectious diseases and reducing childhood mortality. Despite efforts by the Kenyan government to make vaccines accessible, including providing most routine vaccines free of charge, immunization coverage remains a public health concern, with disparities across geographic regions and population groups.

Children do not choose whether they are immunized, yet they bear the consequences of missed vaccinations. Understanding why some children receive the recommended vaccines while others do not is therefore essential in identifying gaps in access and informing more effective public health interventions.

This project investigates factors associated with immunization coverage among children aged 12–23 months in Kenya using data from the 2022 Kenya Demographic and Health Survey (KDHS). It focuses on three broad areas: maternal factors, geographic accessibility to healthcare services and cultural factors, particularly religion and ethnicity.

The study uses statistical analysis to examine the relationship between these factors and immunization status, with the aim of identifying factors associated with incomplete immunization and contributing to evidence-based efforts to improve coverage in Kenya.

## Research Objectives
### Main objective

To identify and analyze factors influencing low immunization coverage among children aged 12–23 months in Kenya.

### Specific Objectives

1. To investigate maternal factors affecting immunization coverage among children aged 12–23 months in Kenya.
2. To investigate the impact of geographic accessibility on immunization rates among children aged 12–23 months in Kenya.
3. To determine how cultural factors (religion and ethnicity) influence immunization coverage among children aged 12–23 months in Kenya.

## Dataset
- Data source: Kenya Demographic and Health Survey 2022 (KDHS)
- Study population: Children aged 12–23 months in Kenya
- Analytical sample: 3,679 children.
- Study outcome: Immunization coverage, classified as fully vaccinated or not fully vaccinated.
- Explanatory variables: Maternal characteristics: Maternal age, level of education and literacy, geographic accessibility: Place of residence (urban or rural) and distance to a health facility, and cultural factors: religion and ethnicity.

## Methodology

### Study Design & Data Source
This study uses a **cross-sectional design** based on secondary data from the **2022 Kenya Demographic and Health Survey (KDHS)** Birth Recode (`KEBR8CFL.DTA`), publicly available via [The DHS Program](https://dhsprogram.com). The KDHS uses a **two-stage stratified sampling design** (stratified by urban/rural residence across counties/regions) to produce a nationally representative sample of Kenya.

### Study Population & Data Processing
Data cleaning, recoding, and analysis were performed in **R** (`haven`, `tidyverse`, `gtsummary`, `table1`, `ggplot2`).
* **Inclusion criteria:** Living children (`b5 = 1`) aged **12–23 months** (`b19 = 12–23`), yielding an analytical sample of **3,679 children**.
* **Unique identifier:** A composite child ID (`caseid` + `bidx`) was constructed to uniquely identify each birth and prevent same-sex twins or siblings sharing a mother's ID from being dropped as duplicates.
* **Outcome variable (`immunizationidicate`):** A binary indicator derived from maternal recall and vaccination card records across the 8 basic antigen doses (`h2`, `h4`, `h6`, `h8`, `h9`, `h51`, `h52`, `h53` — BCG, 3 doses of Polio, 3 doses of DPT/Pentavalent, and Measles):
  * `0` = **Fully Immunized** (n = 2,338; 63.6%)
  * `1` = **Incomplete / Low Immunization** (n = 1,341; 36.4%) — *modeled event*
* **Explanatory variables:** Grouped into three domains and recoded into factors:
  * **Maternal:** Age (`v447a`), education (`v106`), literacy (`v155`), and household wealth index (`v190a`).
  * **Geographic:** Place of residence (`v102`) and perceived distance to a health facility (`v467d`).
  * **Cultural:** Religion (`v130`) and ethnicity (`v131`).

### Statistical Analysis
1. **Descriptive Analysis:** Frequencies and percentages summarized sample characteristics and immunization coverage across all predictor groups.
2. **Bivariate Analysis:** Pearson's **Chi-square test** assessed unadjusted associations between each independent variable and immunization status (significance threshold: *p* < 0.05):
   $$\chi^2 = \sum \frac{(O_i - E_i)^2}{E_i}$$
   where $O_i$ is the observed frequency and $E_i$ is the expected frequency.
3. **Multivariable Logistic Regression:** Binary logistic regression estimated the independent effect of maternal, geographic, and cultural factors on the odds of **incomplete/low immunization**, adjusting for confounding:
   $$\log\left(\frac{p}{1 - p}\right) = \beta_0 + \beta_1 X_1 + \beta_2 X_2 + \cdots + \beta_k X_k$$
   where $p$ is the probability that a child is **not fully immunized**, $\beta_0$ is the intercept, and $\beta_k$ is the regression coefficient for predictor $X_k$. Results are reported as **Adjusted Odds Ratios** ($\text{AOR} = e^{\beta_k}$) with 95% confidence intervals:
   * **OR > 1:** Higher odds of incomplete/low immunization
   * **OR < 1:** Lower odds of incomplete/low immunization (protective factor)
   * **OR = 1:** No association

## Tools & Technologies
* **Language:** R
* **Data Handling & Cleaning:** `haven`, `dplyr`, `tidyverse`, `labelled`
* **Statistical Analysis:** Base R (`glm`, `chisq.test`), `gtsummary`, `table1`
* **Visualization:** `ggplot2`, Base R graphics
* **Version Control & Documentation:** Git, GitHub
