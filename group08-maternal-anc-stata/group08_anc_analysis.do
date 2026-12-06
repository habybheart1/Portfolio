********************************************************************************
* Group 08 | Maternal Healthcare Utilization Analysis Using STATA
* Module 2, Session 3 — STATA
* Topic: Socioeconomic and Demographic Factors Associated with Antenatal Care
*        (ANC) Utilization in Nigeria
* Dataset: nigeria_anc_dataset.csv / nigeria_anc_dataset.dta (N = 350)
********************************************************************************

clear all
set more off
version 17.0

* Start analysis log
capture log close
log using "group08_anc_analysis.log", text replace

*===============================================================================
* TASK (b): IMPORT AND EXAMINE DATASET STRUCTURE
*===============================================================================
display _newline "=== TASK (b): IMPORT & EXAMINE DATASET STRUCTURE ==="

* Import original simulated CSV dataset (N = 350)
import delimited "nigeria_anc_dataset.csv", clear varnames(1)

* Label dataset and variables
label data "Nigeria Maternal Antenatal Care Utilization Dataset (Group 08)"
label variable id          "Respondent ID"
label variable age         "Maternal age (years)"
label variable education   "Highest educational attainment"
label variable income      "Monthly household income (NGN)"
label variable employment  "Employment status"
label variable parity      "Number of previous live births"
label variable distance_km "Distance to nearest health facility (km)"
label variable residence   "Place of residence"
label variable anc_visits  "Number of antenatal care visits"

* Define and attach value labels
label define edu_lbl 0 "No formal education" 1 "Primary" 2 "Secondary" 3 "Tertiary"
label define emp_lbl 0 "Unemployed" 1 "Employed"
label define res_lbl 0 "Rural" 1 "Urban"

label values education  edu_lbl
label values employment emp_lbl
label values residence  res_lbl

* Save as native STATA .dta dataset
save "nigeria_anc_dataset.dta", replace

* Examine dataset structure
describe
codebook, compact
summarize age income parity distance_km anc_visits, detail
list id age education income employment parity distance_km residence anc_visits in 1/10, clean

*===============================================================================
* TASK (e) & (c): GENERATE AT LEAST THREE NEW VARIABLES (generate / replace)
*===============================================================================
display _newline "=== TASK (e): GENERATE NEW VARIABLES ==="

* 1. Binary indicator for WHO minimum standard (>= 4 ANC visits)
generate adequate_anc = 0
replace  adequate_anc = 1 if anc_visits >= 4 & !missing(anc_visits)
label variable adequate_anc "Adequate ANC utilization (>= 4 visits)"
label define adeq_lbl 0 "Inadequate (<4 visits)" 1 "Adequate (>=4 visits)"
label values adequate_anc adeq_lbl

* 2. Binary indicator for WHO 2016 recommended standard (>= 8 ANC contacts)
generate who8_anc = (anc_visits >= 8) if !missing(anc_visits)
label variable who8_anc "WHO 2016 ANC contact target (>= 8 visits)"
label define who8_lbl 0 "<8 visits" 1 ">=8 visits"
label values who8_anc who8_lbl

* 3. Natural logarithm of monthly household income (normalizes right skew)
generate log_income = ln(income)
label variable log_income "Log monthly household income (ln NGN)"

* 4. Categorical maternal age group
generate age_group = .
replace  age_group = 1 if age >= 15 & age <= 24
replace  age_group = 2 if age >= 25 & age <= 34
replace  age_group = 3 if age >= 35 & age <= 49
label variable age_group "Maternal age group"
label define agegrp_lbl 1 "15-24 (Young)" 2 "25-34 (Prime)" 3 "35-49 (Older)"
label values age_group agegrp_lbl

* 5. Categorical distance-to-facility barrier
generate dist_cat = .
replace  dist_cat = 1 if distance_km < 5
replace  dist_cat = 2 if distance_km >= 5 & distance_km <= 10
replace  dist_cat = 3 if distance_km > 10 & !missing(distance_km)
label variable dist_cat "Distance to nearest health facility category"
label define dist_lbl 1 "Near (<5 km)" 2 "Moderate (5-10 km)" 3 "Far (>10 km)"
label values dist_cat dist_lbl

* Verify newly generated variables
describe adequate_anc who8_anc log_income age_group dist_cat
tabulate adequate_anc
tabulate who8_anc
tabulate age_group
tabulate dist_cat

* Save enriched working dataset
save "nigeria_anc_analysis.dta", replace

*===============================================================================
* TASK (c): SORT AND LIST DEMONSTRATIONS
*===============================================================================
display _newline "=== TASK (c): SORT AND LIST ==="

* Sort descending by anc_visits and ascending by id, list top 5 utilizers
gsort -anc_visits +id
list id age education income residence distance_km anc_visits in 1/5, clean

* Restore natural sort order by respondent ID
sort id

*===============================================================================
* TASK (d): LOGICAL AND RELATIONAL OPERATORS TO SELECT RESPONDENTS
*===============================================================================
display _newline "=== TASK (d): LOGICAL & RELATIONAL OPERATORS ==="

* 1. Rural respondents living > 10 km from nearest health facility (& and == and >)
count if residence == 0 & distance_km > 10
summarize anc_visits if residence == 0 & distance_km > 10
list id age education distance_km anc_visits if residence == 0 & distance_km > 10 in 1/20, clean

* 2. Socioeconomically disadvantaged women with inadequate ANC (|, ==, <, &)
count if (education == 0 | income < 40000) & anc_visits < 4
summarize anc_visits if (education == 0 | income < 40000) & anc_visits < 4

* 3. Zero-utilization respondents (==)
count if anc_visits == 0
tabulate residence if anc_visits == 0

* 4. Young mothers (15-24) with parity >= 2 (>=, <=, &)
count if age >= 15 & age <= 24 & parity >= 2
summarize anc_visits if age >= 15 & age <= 24 & parity >= 2

* 5. Urban employed mothers achieving adequate ANC (==, &, >=)
count if residence == 1 & employment == 1 & anc_visits >= 4
summarize anc_visits if residence == 1 & employment == 1 & anc_visits >= 4

*===============================================================================
* TASK (f): DESCRIPTIVE ANALYSIS AND GROUP COMPARISONS
*===============================================================================
display _newline "=== TASK (f): DESCRIPTIVE ANALYSIS & GROUP COMPARISONS ==="

* Overall descriptive profile
summarize age income log_income parity distance_km anc_visits adequate_anc who8_anc
tabulate residence
tabulate education
tabulate employment

* Compare ANC visits across groups (mean, SD, and hypothesis tests)
* 1. Residence (Rural vs Urban) — Two-sample t-test & Chi-square
tabstat anc_visits, by(residence) stats(n mean sd median iqr)
ttest anc_visits, by(residence)
tabulate residence adequate_anc, row chi2

* 2. Employment status — Two-sample t-test
tabstat anc_visits, by(employment) stats(n mean sd median iqr)
ttest anc_visits, by(employment)

* 3. Educational attainment — One-way ANOVA & Chi-square
tabstat anc_visits, by(education) stats(n mean sd median iqr)
oneway anc_visits education, tabulate
tabulate education adequate_anc, row chi2

* 4. Distance category — One-way ANOVA & Chi-square
tabstat anc_visits, by(dist_cat) stats(n mean sd median iqr)
oneway anc_visits dist_cat, tabulate
tabulate dist_cat adequate_anc, row chi2

* 5. Maternal age group — One-way ANOVA
tabstat anc_visits, by(age_group) stats(n mean sd median iqr)
oneway anc_visits age_group, tabulate

*===============================================================================
* TASK (g): REGRESSION MODELING & DIAGNOSTICS
*===============================================================================
display _newline "=== TASK (g): REGRESSION MODELS & DIAGNOSTICS ==="

* Check unconditional mean vs variance of count outcome anc_visits
summarize anc_visits, detail

* Model 1 (Baseline / Task c requirement): OLS Linear Regression (regress)
regress anc_visits age i.education log_income employment parity distance_km residence
estat vif
estat hettest

* Model 2 (Primary Selected Model): Poisson Regression for Count Outcome
* Justified because anc_visits is a non-negative integer count (0-12) and
* conditional Pearson goodness-of-fit shows no significant overdispersion.
poisson anc_visits age i.education log_income employment parity distance_km residence
poisson anc_visits age i.education log_income employment parity distance_km residence, irr
estat gof
estat ic

* Model 3 (Complementary Policy Model): Logistic Regression for Adequate ANC (>=4)
logit adequate_anc age i.education log_income employment parity distance_km residence
logit adequate_anc age i.education log_income employment parity distance_km residence, or

*===============================================================================
* VISUALIZATIONS (SAVED TO charts/)
*===============================================================================
display _newline "=== GENERATING CHARTS ==="

* 1. Distribution of Antenatal Care Visits
histogram anc_visits, discrete frequency addlabel ///
    title("Distribution of Antenatal Care (ANC) Visits in Nigeria (N = 350)") ///
    xtitle("Number of ANC Visits") ytitle("Number of Respondents") ///
    xline(4, lcolor(red) lpattern(dash)) ///
    note("Dashed line indicates WHO minimum threshold (4 visits).")
graph export "charts/fig1_anc_distribution.png", replace width(1200)

* 2. Mean ANC Visits by Educational Attainment and Residence
graph bar (mean) anc_visits, over(residence) over(education) ///
    asyvars blabel(bar, format(%4.2f)) ///
    title("Mean ANC Visits by Maternal Education and Residence") ///
    ytitle("Mean Number of ANC Visits") ///
    legend(title("Residence"))
graph export "charts/fig2_anc_by_education_residence.png", replace width(1200)

* 3. ANC Visits vs. Distance to Health Facility
twoway (scatter anc_visits distance_km, mcolor(navy%45) jitter(2)) ///
       (lfit anc_visits distance_km, lcolor(cranberry) lwidth(medthick)), ///
    title("Antenatal Care Visits vs. Distance to Nearest Health Facility") ///
    xtitle("Distance to Nearest Health Facility (km)") ///
    ytitle("Number of ANC Visits") ///
    legend(order(1 "Observed respondents" 2 "Linear fit"))
graph export "charts/fig3_anc_vs_distance.png", replace width(1200)

* 4. Adequate ANC Utilization (>=4 Visits) by Distance Category
graph bar (mean) adequate_anc, over(dist_cat) blabel(bar, format(%4.2f)) ///
    title("Proportion Achieving Adequate ANC (>=4 Visits) by Distance") ///
    ytitle("Proportion with >= 4 ANC Visits")
graph export "charts/fig4_adequate_anc_by_distance.png", replace width(1200)

* Close log
log close
display _newline "=== ANALYSIS COMPLETE ==="
