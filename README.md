# Botswana's 1980 Free Primary Education Policy: Schooling and Civic Participation

**Author:** Philips Ametsikor
**Language:** Stata (single do-file)

## Research question

In 1980 Botswana abolished primary school fees. This project asks whether that
Free Primary Education (FPE) policy changed:

1. **How far people got in school**: completing primary school, and completing secondary school.
2. **Whether they take part in public life**: voting in the most recent national election, and satisfaction with how democracy works.

## Data

The analysis pools five rounds of the **Afrobarometer** survey for Botswana:

| Round | Fieldwork year | Election asked about | File name expected by the code |
|-------|----------------|----------------------|--------------------------------|
| R1 | 1999 | 1999 | `bot_r1_data.sav` |
| R3 | 2005 | 2004 | `bot_r3_data.sav` |
| R4 | 2008 | 2004 | `bot_r4_data.sav` |
| R5 | 2012 | 2009 | `bot_r5_data_july_2015.sav` |
| R7 | 2017 | 2014 | `bot_r7_data_eng.sav` |

Each survey is matched to the last national election held before fieldwork.

**How to get the data:** the raw files are not included in this repository.
Download the Botswana SPSS (`.sav`) datasets for Rounds 1, 3, 4, 5 and 7 from the
Afrobarometer data portal (<https://www.afrobarometer.org/data/>), and save them
in the project root folder under the file names above.

## Method

### Measuring exposure to FPE

Birth year is recovered as `yob = survey year − age`. Assuming primary school
runs from age 6 to 12, exposure is the number of primary-school years a person
spent in 1980 or later:

- `years_of_fpe_exposure` = `yob − 1967`, bounded between 0 and 7
- `intensity` = `years_of_fpe_exposure / 7` (0 = no exposure, 1 = full exposure)
- The 1968 cohort is the first with any exposure; the 1974 cohort is the first fully exposed.
- `fpe_any` is a binary alternative (born 1968 or later).

### Identification strategy

Exposure varies by birth cohort, so the design compares cohorts on either side
of the reform while allowing for underlying trends across cohorts. The main
specification is a linear probability model:

```
y_i = β · intensity_i + γ1 · ctrend_pre_i + γ2 · ctrend_post_i + X_i'δ + round FE + ε_i
```

- `ctrend_pre` / `ctrend_post`: a piecewise-linear cohort trend with a kink at 1968,
  so the cohort slope can differ before and after the reform.
- `X`: female and urban indicators (Model 2; Model 1 omits them).
- Round fixed effects absorb differences between survey waves.
- Standard errors are clustered by year of birth.

β captures the change in the outcome from going from no free schooling to all
seven years, over and above the cohort trends.

### Sample and coding rules

- Respondents with missing age are dropped (age determines birth year); the
  sample is restricted to birth cohorts 1930–2000.
- Refusals, "don't know" and blanks stay missing; only valid answer codes are recoded.
- Answer codes differ across rounds (for example, R1 codes gender the other way
  round from later rounds), so each round is recoded against its own value labels.
- Voting is set to missing for respondents who were under 18 at the reference election.
- `assert` statements check the key coding rules before analysis.

### Robustness checks

- Binary treatment (`fpe_any`) in place of intensity
- Narrower birth-cohort windows: 1930–2000, 1953–1983, 1958–1978
- Placebo reforms (1958, 1962, 1966) estimated on unexposed cohorts only (born 1967 or earlier)
- Alternative school-entry ages: 5–11, 6–12, 7–13
- Satisfaction with democracy with "not a democracy" coded as dissatisfied
- Voting with self-reported "too young" set to missing
- Voting excluding Round 1 (where the survey and election years coincide)

### Heterogeneity and mechanisms

- FPE × female and FPE × urban interactions for the education outcomes
- None / partial / full exposure groups instead of linear intensity
- Civic outcomes conditioning on education (descriptive)
- Event-study-style cohort profiles in 3-year birth bins relative to 1965–67

## Requirements

- **Stata 16 or later** (the code uses `import spss`, which was added in Stata 16, and `putpdf`).
- **`estout`** (for `esttab`), from SSC. The script tries to install it
  automatically; if that fails, it skips `tab_full.tex` and still writes the other tables.

```stata
ssc install estout, replace
```

## How to run

1. Place the five Afrobarometer `.sav` files in one folder.
2. Open `fpe_analysis_Philips_Ametsikor.do` and set the root path on line 19:
   ```stata
   global root "/path/to/your/folder"
   ```
3. Run the whole file:
   ```stata
   do fpe_analysis_Philips_Ametsikor.do
   ```

The script creates `$root/out/` (and `$root/out/tables/`) and writes all outputs there.

## File structure

```
.
├── README.md
└── fpe_analysis_Philips_Ametsikor.do   # cleaning, analysis, tables and figures
```

The do-file runs in this order:

1. **Data cleaning:** import and harmonise each round (R1, R3, R4, R5, R7)
2. **Merge:** append rounds, drop missing age, label rounds
3. **Exposure:** build birth year, FPE intensity and cohort trends
4. **Voting eligibility:** link each round to its election and set voting to missing for under-18s
5. **Validate and save:** run assertions and save the harmonised dataset
6. **Descriptive statistics**
7. **Main analysis:** Models 1 and 2
8. **Robustness checks**
9. **Heterogeneity and mechanisms**
10. **Export tables:** LaTeX and PDF
11. **Figures**

## Outputs

All outputs are written to `$root/out/`. Results are not stored in this
repository; run the do-file to reproduce them.

**Data**
- `botswana_fpe_harmonised.dta` / `.csv`: the cleaned, pooled analysis dataset
- `cohort_means.csv`: outcome means by birth year (cells with at least 20 respondents)
- `fpe_analysis.log`: the full log, with sample counts, descriptive tables and all regression output

**Tables** (`out/tables/`)
- `tab_main.tex` / `.pdf`: **Table 1**, main estimates (Model 1, Model 2, binary treatment) for all four outcomes, plus the mean among unexposed cohorts
- `tab_windows.tex` / `.pdf`: **Table 2**, estimates for narrower birth-cohort windows
- `tab_entryage.tex` / `.pdf`: **Table 3**, estimates under alternative school-entry ages
- `tab_full.tex`: full Model 2 table with controls (requires `estout`)

**Figures** (`out/`)
- `fig1_primary_by_cohort.png`: primary completion by birth cohort
- `fig2_secondary_by_cohort.png`: secondary completion by birth cohort
- `fig3_voted_by_cohort.png`: turnout by birth cohort
- `fig4_satdem_by_cohort.png`: satisfaction with democracy by birth cohort
- `fig5_cohort_profile_{educ_prim,educ_sec,voted,satdem}.png`: adjusted 3-year cohort profiles with 95% confidence intervals
- `fig6_turnout_by_round.png`: turnout by birth cohort, separately by survey round

Figures 1–4 shade the partially exposed cohorts (1968–1974), mark the first
exposed (1968, dashed) and first fully exposed (1974, dotted) cohorts, and add a
lowess fit.

## Data citation

Afrobarometer Data, Botswana, Rounds 1, 3, 4, 5 and 7. Available at
<https://www.afrobarometer.org>.
