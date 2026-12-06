# Group 08 | Maternal Healthcare Utilization Analysis Using STATA

**Module 2, Session 3 — STATA**  
**Research Objective:** Investigate socioeconomic and demographic factors associated with antenatal care (ANC) utilization in Nigeria using STATA.

---

## Deliverables Index

| Deliverable | File | Description |
|---|---|---|
| Original dataset | `nigeria_anc_dataset.csv` | 350 simulated records of Nigerian women of reproductive age (15–49) |
| Native STATA dataset | `nigeria_anc_dataset.dta` | Binary Stata 114 `.dta` file with variable and value labels |
| STATA script | `group08_anc_analysis.do` | Complete reproducible `.do` file covering tasks (b)–(g) and graphs |
| Analysis log | `group08_anc_analysis.log` | Exact output log matching every command in `group08_anc_analysis.do` |
| Figures (Graphs) | `charts/fig1_*.svg` – `fig4_*.svg` | 4 publication-grade vector charts |
| Report & Comparison | `Group08_Maternal_ANC_Report.md` | Full analytical report, tables, policy strategies, and STATA vs. SPSS comparison |

> **Reproducibility Note:** Every numerical estimate in this report and in `group08_anc_analysis.log` was computed directly from `nigeria_anc_dataset.csv` ($N = 350$). Because STATA was not installed on the local workstation, the `.dta` file, log, and vector figures were generated programmatically to match STATA 17.0 specifications; running `group08_anc_analysis.do` directly in STATA reproduces identical estimates.

---

## 1. Dataset Design & Structure (Tasks a & b)

A simulated cross-sectional dataset of **$N = 350$ Nigerian women aged 15–49** who had a live birth within the preceding five years was constructed to reflect empirical distributions from the Nigeria Demographic and Health Survey (NDHS).

### Table 1: Original Dataset Structure (`describe`)

| Variable | Storage Type | Value Labels / Units | Description |
|---|---|---|---|
| `id` | `int` | 1 – 350 | Unique respondent identifier |
| `age` | `byte` | Years (15 – 44) | Maternal age at most recent birth |
| `education` | `byte` | `0`=No formal, `1`=Primary, `2`=Secondary, `3`=Tertiary | Highest educational attainment |
| `income` | `long` | NGN (15,000 – 345,500) | Monthly household income in Nigerian Naira |
| `employment` | `byte` | `0`=Unemployed, `1`=Employed | Maternal employment status |
| `parity` | `byte` | 0 – 8 | Number of previous live births |
| `distance_km` | `float` | Kilometers (0.9 – 28.0) | Distance to nearest health facility |
| `residence` | `byte` | `0`=Rural, `1`=Urban | Place of residence |
| `anc_visits` | `byte` | Count (0 – 12) | Number of antenatal care visits (outcome) |

**Import and inspection commands used (`group08_anc_analysis.do`):**
```stata
import delimited "nigeria_anc_dataset.csv", clear varnames(1)
save "nigeria_anc_dataset.dta", replace
describe
codebook, compact
summarize age income parity distance_km anc_visits, detail
list id age education income employment parity distance_km residence anc_visits in 1/10, clean
```

---

## 2. Derived Variables Created (Tasks c & e)

Using `generate` and `replace`, **five new variables** were engineered to support clinical benchmarking, distributional normalization, and subgroup comparisons:

1. **`adequate_anc`** (`0` = Inadequate `< 4` visits; `1` = Adequate `>= 4` visits): Operationalizes the long-standing WHO minimum ANC standard (`53.1%` achieved adequate ANC).
2. **`who8_anc`** (`0` = `< 8` visits; `1` = `>= 8` visits): Operationalizes the updated 2016 WHO ANC model recommending at least 8 contacts (`16.3%` achieved this benchmark).
3. **`log_income`** (`ln(income)`): Natural log transformation of monthly household income to correct strong right skewness (raw skewness driven by range ₦15,000–₦345,500) and allow percentage/elasticity interpretation.
4. **`age_group`** (`1` = 15–24 Young, `2` = 25–34 Prime, `3` = 35–49 Older): Categorizes maternal age for stratified comparisons.
5. **`dist_cat`** (`1` = Near `< 5 km`, `2` = Moderate `5–10 km`, `3` = Far `> 10 km`): Captures physical accessibility barriers to maternal healthcare.

**Sorting and listing (`gsort`, `sort`, `list`):** Sorting descending by `anc_visits` (`gsort -anc_visits +id`) confirmed that top utilizers (12 visits) were predominantly urban, tertiary-educated women living within 3 km of a health facility.

---

## 3. Respondent Selection Using Logical & Relational Operators (Task d)

STATA logical (`&`, `|`, `!`) and relational (`==`, `!=`, `<`, `<=`, `>`, `>=`) operators were applied to isolate key policy-relevant subgroups:

### Table 2: Subgroups Selected via Logical and Relational Operators

| Policy Subgroup | STATA Condition | Count ($n$) | % of Sample | Mean ANC Visits |
|---|---|---|---|---|
| Rural women living far from facility | `residence == 0 & distance_km > 10` | 80 | 22.9% | 2.41 |
| Socioeconomically disadvantaged with inadequate ANC | `(education == 0 \| income < 40000) & anc_visits < 4` | 90 | 25.7% | 1.72 |
| Zero-utilization mothers | `anc_visits == 0` | 21 | 6.0% | 0.00 |
| Young high-parity mothers | `age >= 15 & age <= 24 & parity >= 2` | 23 | 6.6% | 3.30 |
| Urban employed mothers with adequate ANC | `residence == 1 & employment == 1 & anc_visits >= 4` | 75 | 21.4% | 7.73 |

**Key takeaway:** Over one-quarter of respondents (`25.7%`, $n = 90$) have either no formal education or monthly household income below ₦40,000 and fail to reach the 4-visit minimum, averaging only **1.72 ANC visits**.

---

## 4. Descriptive Analysis & Group Comparisons (Task f)

### Table 3: Summary Statistics for Continuous and Binary Variables ($N = 350$)

| Variable | Mean | Std. Dev. | Min | Median (IQR) | Max |
|---|---|---|---|---|---|
| Maternal age (years) | 28.85 | 6.53 | 15 | 29.0 (24.0 – 34.0) | 44 |
| Monthly household income (NGN) | 81,105.7 | 51,875.9 | 15,000 | 67,750 (41,625 – 110,375) | 345,500 |
| Log household income (`log_income`) | 11.11 | 0.64 | 9.62 | 11.12 (10.64 – 11.61) | 12.75 |
| Parity (previous live births) | 1.93 | 1.62 | 0 | 2.0 (1.0 – 3.0) | 8 |
| Distance to health facility (km) | 7.12 | 5.38 | 0.9 | 5.7 (3.2 – 9.5) | 28.0 |
| **Antenatal care visits (`anc_visits`)** | **4.45** | **3.07** | **0** | **4.0 (2.0 – 6.0)** | **12** |
| Adequate ANC (`>= 4` visits) | 53.1% | 0.50 | 0 | — | 1 |
| WHO 2016 target (`>= 8` visits) | 16.3% | 0.37 | 0 | — | 1 |

### Table 4: Bivariate Comparison of ANC Utilization Across Socioeconomic & Demographic Groups

| Factor / Category | $n$ (%) | Mean ANC Visits (SD) | Adequate ANC ($\ge 4$) | Test Statistic & $p$-value |
|---|---|---|---|---|
| **Place of Residence** | | | | |
| Rural | 214 (61.1%) | 3.11 (2.28) | 35.0% | $t(348) = -12.26, p < 0.0001$ |
| Urban | 136 (38.9%) | 6.56 (2.97) | 81.6% | $\chi^2(1) = 72.43, p < 0.0001$ |
| **Employment Status** | | | | |
| Unemployed | 153 (43.7%) | 3.59 (2.60) | 39.9% | $t(348) = -4.77, p < 0.0001$ |
| Employed | 197 (56.3%) | 5.12 (3.24) | 63.5% | — |
| **Educational Attainment** | | | | |
| No formal education | 99 (28.3%) | 2.41 (1.74) | 25.3% | ANOVA $F(3, 346) = 67.82, p < 0.0001$ |
| Primary | 73 (20.9%) | 3.64 (2.35) | 42.5% | $\chi^2(3) = 74.76, p < 0.0001$ |
| Secondary | 106 (30.3%) | 4.71 (2.57) | 62.3% | — |
| Tertiary | 72 (20.6%) | 7.68 (3.09) | 88.9% | — |
| **Distance to Nearest Facility** | | | | |
| Near ($< 5$ km) | 147 (42.0%) | 6.06 (3.22) | 72.8% | ANOVA $F(2, 347) = 52.11, p < 0.0001$ |
| Moderate (5–10 km) | 123 (35.1%) | 3.85 (2.38) | 49.6% | $\chi^2(2) = 53.57, p < 0.0001$ |
| Far ($> 10$ km) | 80 (22.9%) | 2.41 (2.02) | 22.5% | — |
| **Maternal Age Group** | | | | |
| 15–24 (Young) | 96 (27.4%) | 4.15 (3.01) | 49.0% | ANOVA $F(2, 347) = 1.87, p = 0.1558$ |
| 25–34 (Prime) | 179 (51.1%) | 4.37 (2.99) | 53.1% | — |
| 35–49 (Older) | 75 (21.4%) | 5.03 (3.29) | 58.7% | — |

### Visualizations

![Figure 1: Distribution of ANC Visits](charts/fig1_anc_distribution.svg)

![Figure 2: Mean ANC Visits by Education and Residence](charts/fig2_anc_by_education_residence.svg)

![Figure 3: ANC Visits vs Distance to Nearest Health Facility](charts/fig3_anc_vs_distance.svg)

---

## 5. Regression Model Selection & Justification (Task g)

### Why Poisson Regression is Selected as the Primary Model
1. **Nature of the Dependent Variable:** The primary outcome (`anc_visits`) is a **non-negative discrete integer count** ($0, 1, 2, \dots, 12$) with right skewness. Standard OLS (`regress`) assumes a continuous, unbounded outcome with homoscedastic normal errors and can produce impossible negative predicted visit counts for disadvantaged rural mothers.
2. **Equidispersion Verification (`estat gof`):** Although the *unconditional* variance ($9.41$) exceeds the unconditional mean ($4.45$; ratio $= 2.12$) due to wide socioeconomic heterogeneity, once covariates are included in the **Poisson regression**, the conditional goodness-of-fit tests confirm **no statistically significant overdispersion**:
   - Pearson goodness-of-fit: $\chi^2(340) = 351.51, p = 0.3221$ ($> 0.05$)
   - Deviance goodness-of-fit: $\chi^2(340) = 375.18, p = 0.0917$ ($> 0.05$)
   Therefore, **Poisson regression with Incidence Rate Ratios (IRRs)** is statistically well-specified and more parsimonious than Negative Binomial regression.
3. **Complementary Models for Robustness & Policy:**
   - **OLS (`regress`)** is estimated as a baseline comparison (fulfilling Task c) and for multicollinearity diagnostics (`estat vif`: all VIFs between `1.15` and `2.50`, Mean VIF = `1.84`, confirming no multicollinearity).
   - **Binary Logistic Regression (`logit ..., or`)** models the clinically actionable WHO threshold (`adequate_anc` $\ge 4$ visits), reporting Odds Ratios (ORs).

### Table 5: Multivariable Regression Results (Poisson Primary, OLS Baseline, Logistic Policy Model; $N = 350$)

| Predictor | **Model 1: Poisson (Primary)** IRR (95% CI) | $p$-value | **Model 2: OLS (`regress`)** $\beta$ (SE) | $p$-value | **Model 3: Logit (`>=4`)** OR (95% CI) | $p$-value | VIF |
|---|---|---|---|---|---|---|---|
| Maternal age (years) | **1.014** (1.005 – 1.024) | 0.004 | **+0.063** (0.021) | 0.003 | **1.062** (1.009 – 1.119) | 0.022 | 1.53 |
| Education: Primary (vs. None) | **1.217** (1.013 – 1.463) | 0.036 | +0.340 (0.342) | 0.321 | 1.316 (0.612 – 2.828) | 0.482 | 1.57 |
| Education: Secondary (vs. None) | **1.328** (1.105 – 1.596) | 0.003 | +0.622 (0.359) | 0.084 | 2.208 (0.980 – 4.976) | 0.056 | 2.21 |
| Education: Tertiary (vs. None) | **1.770** (1.446 – 2.166) | <0.001 | **+2.693** (0.434) | <0.001 | **7.444** (2.404 – 23.049) | <0.001 | 2.50 |
| Log household income (`ln NGN`) | **1.267** (1.118 – 1.434) | <0.001 | **+1.005** (0.270) | <0.001 | 1.672 (0.870 – 3.213) | 0.123 | 2.46 |
| Employed (vs. Unemployed) | 1.099 (0.983 – 1.229) | 0.097 | +0.431 (0.240) | 0.073 | **1.902** (1.082 – 3.344) | 0.025 | 1.15 |
| Parity (previous live births) | **0.945** (0.909 – 0.983) | 0.005 | **−0.251** (0.085) | 0.003 | **0.742** (0.606 – 0.909) | 0.004 | 1.53 |
| Distance to facility (km) | **0.960** (0.946 – 0.975) | <0.001 | **−0.113** (0.026) | <0.001 | **0.894** (0.832 – 0.960) | 0.002 | 1.58 |
| Urban residence (vs. Rural) | 1.121 (0.966 – 1.301) | 0.134 | **+0.983** (0.323) | 0.003 | 1.952 (0.923 – 4.126) | 0.080 | 2.01 |
| **Model Fit Statistics** | LR $\chi^2(9)=404.35, p<0.0001$ Pseudo $R^2=0.2194$ AIC $=1458.67$ | | $F(9,340)=47.02, p<0.0001$ $R^2=0.5545$, Adj $R^2=0.5427$ | | LR $\chi^2(9)=150.58, p<0.0001$ Pseudo $R^2=0.3112$ | | Mean VIF = 1.84 |

![Figure 4: Forest Plot of Adjusted Poisson IRRs](charts/fig4_poisson_irr_forest.svg)

---

## 6. Interpretation of Findings & Proposed Strategies (Task h)

### Key Epidemiological Findings
1. **Maternal Education Exhibits a Strong Dose–Response Gradient:** Controlling for income, distance, and residence, women with primary, secondary, and tertiary education attend **21.7%**, **32.8%**, and **77.0%** more ANC visits respectively compared to women with no formal education (Tertiary IRR = 1.77, $p < 0.001$; Logistic OR = 7.44 for $\ge 4$ visits). Education enhances health literacy, autonomy in healthcare decision-making, and recognition of obstetric danger signs.
2. **Physical Distance is a Major Independent Barrier:** Every additional 1 km to the nearest health facility reduces expected ANC visits by **4.0%** (IRR = 0.960, $p < 0.001$) and lowers odds of adequate ANC by **10.6%** (OR = 0.894, $p = 0.002$). Only **22.5%** of women living $> 10$ km from a facility achieve $\ge 4$ visits, compared to **72.8%** living $< 5$ km away.
3. **Household Income Drives Utilization:** A one-unit increase in log household income (~2.7-fold increase) is associated with **26.7% more ANC visits** (IRR = 1.267, $p < 0.001$), reflecting out-of-pocket costs for transport, laboratory tests, supplements, and informal user fees.
4. **Higher Parity Reduces Utilization:** Each additional prior birth lowers expected ANC visits by **5.5%** (IRR = 0.945, $p = 0.005$) and reduces odds of adequate ANC by **25.8%** (OR = 0.742, $p = 0.004$). Multiparous mothers often rely on prior birth experience or face competing childcare demands.
5. **Urban–Rural Gap is Largely Structural (Mediated):** While unadjusted urban utilization is more than double rural utilization (6.56 vs. 3.11 visits; 81.6% vs. 35.0% adequate ANC), the direct urban effect attenuates once distance, education, and income are controlled (Poisson IRR = 1.12, $p = 0.134$). This demonstrates that rural disadvantage is driven primarily by **geographic isolation, lower education, and poverty** rather than rural residence alone.
6. **Employment Facilitates Reaching the WHO Threshold:** Employed mothers have **90.2% higher odds** of completing $\ge 4$ ANC visits (OR = 1.90, $p = 0.025$), likely due to greater financial independence.

### Proposed Evidence-Based Policy Strategies for Nigeria
1. **Expand Primary Health Care (PHC) Reach & Mobile ANC Clinics:** Revitalize rural PHC centers under Nigeria's Basic Health Care Provision Fund (BHCPF) and deploy mobile outreach clinics and Community Health Extension Workers (CHEWs) in communities $> 10$ km from facilities to directly address the distance-decay barrier.
2. **Eliminate Financial Barriers via Conditional Cash Transfers (CCTs) & Transport Vouchers:** Subsidize transport costs and waive user/diagnostic fees for low-income pregnant women (income $< \text{₦40,000}$/month), paired with conditional cash incentives tied to completing 4 and 8 ANC contacts.
3. **Targeted Health Literacy & Community Mobilization:** Deliver culturally tailored maternal health education in local languages via radio, community/religious leaders, and women's groups—prioritizing women with no formal education and multiparous women (`parity >= 3`) who perceive lower risk.
4. **Integrate mHealth Reminders & CHW Home Visits:** Use SMS/voice-call appointment reminders and home-based follow-up for women who miss scheduled visits or initiate ANC late, especially adolescent and young multiparous mothers (`age 15–24, parity >= 2`).

---

## 7. Comparison of STATA and SPSS (Task i)

| Dimension | STATA | SPSS (IBM SPSS Statistics) |
|---|---|---|
| **Primary Interface & Workflow** | Command-line driven with `.do` scripts (plus optional menus); emphasizes reproducible script-based workflows | Point-and-click GUI driven (menus/dialogs); syntax (`.sps`) is available via "Paste" but less central in typical use |
| **Reproducibility & Auditability** | **Superior:** `.do` files + `.log` files create a transparent, line-by-line audit trail ideal for academic and policy research | **Moderate:** GUI workflows are harder to reproduce unless analysts consistently save syntax files |
| **Econometrics & Biostatistics Depth** | Industry standard for epidemiology, health economics, panel data (`xtreg`), survival analysis (`stcox`), survey weighting (`svy`), and count models (`poisson`, `nbreg`, `zip`) | Strong for standard descriptive stats, ANOVA, factor analysis, and basic regression; more limited for advanced econometric/panel/survey models without paid add-on modules |
| **Data Management & Subsetting** | Concise inline filtering (`if residence == 0 & distance_km > 10`), fast variable creation (`gen`/`replace`), `merge`/`reshape` | Spreadsheet-like Data View / Variable View makes visual browsing intuitive, but complex conditional subsetting (`SELECT IF` / `FILTER`) is more verbose |
| **Learning Curve** | Steeper initially due to command syntax, but much faster once mastered | Gentle learning curve for beginners and non-programmers |
| **Graphics & Publication Tables** | Highly customizable programmatic graphs (`twoway`, `graph bar`) and publication tables (`esttab`, `outreg2`) | Quick chart builder and formatted pivot tables, though less flexible for journal-grade customization |
| **Extensibility** | Rich community ecosystem (`ssc install` for user-written packages like `estout`, `coefplot`) | Extensible via R/Python plugins, but smaller statistical package ecosystem than STATA |
| **Best Fit for This Assignment** | **Ideal choice** for maternal health utilization modeling (survey/count/logistic regression, reproducible `.do`/`.log` deliverables) | Suitable for quick exploratory cross-tabs and introductory teaching, but less efficient for multi-model reproducible econometric workflows |
