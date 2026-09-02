*Philips Ametsikor
*Project

* Did Botswana's 1980 free primary education policy change how far
* people got in school, and whether they take part in public life?

* This is the do file for my analysis and can replicate all the
* figures and 
* and tables in my summary.

 
clear all
set more off
set varabbrev off
capture log close

*loading from my repository 
*change file path when replicating 
global root "/Users/philipsametsikor/repo/big_lab"
global out  "$root/out"
capture mkdir "$out"
log using "$out/fpe_analysis.log", replace text

* NOTES

* Each survey is matched to the last national election held before it.
* This is the election people are being asked about:
*   R1 1999 -> 1999   R3 2005 -> 2004   R4 2008 -> 2004
*   R5 2012 -> 2009   R7 2017 -> 2014
* Round 1 has no interview date, but its voting question names the 1999
* election, so the interviews came after it.


* Three rules guide all recoding:
* 1. Refusals, "don't knows," and blanks remain missing unless
*    instructed otherwise.
* 2. Only respondents with missing age are dropped because age
*    determines birth year.
* 3. Only valid answer codes are recoded; all others remain missing.


* Codes vary across rounds, so I checked each survey's value labels.

* Data Cleaning and Manipulation

*R1 (1999)

import spss using "$root/bot_r1_data.sav", case(lower) clear
gen byte round = 1
gen int  syear = 1999

* Age: 998+ and negative values are missing.
gen age = q110
replace age = . if age >= 998 | age < 0

* Gender: R1 codes 1=female and 2=male; later rounds reverse this.
gen byte female = (q125 == 1) if inlist(q125,1,2)

* Residence: Q183 codes 1-3 as urban and 4-5 as rural.
gen byte urban = inlist(q183,1,2,3) if inlist(q183,1,2,3,4,5)

* Education: Q112 codes 3+ as primary and 5+ as secondary completion.
gen byte educ_prim = (q112 >= 3) if inrange(q112,1,9)
gen byte educ_sec  = (q112 >= 5) if inrange(q112,1,9)

* Voting: Q89=3 voted; codes 1, 2, 4 and 5 did not.
gen byte voted = .
replace voted = 1 if q89 == 3
replace voted = 0 if inlist(q89,1,2,4,5)

* Democracy: codes 1-2 satisfied and 3, 4 or 6 not satisfied.
gen byte satdem = .
replace satdem = 1 if inlist(q105,1,2)
replace satdem = 0 if inlist(q105,3,4,6)

* Alternative measure also codes "not a democracy" (5) as dissatisfied.
gen byte satdem_nd0 = satdem
replace satdem_nd0 = 0 if q105 == 5

* R1 has no "too young to vote" response.
gen byte tooyoung_self = 0

keep round syear age female urban educ_prim educ_sec voted satdem ///
     satdem_nd0 tooyoung_self
tempfile r1
save `r1'


* R3 (2005; interviews: 28 May–12 June)
import spss using "$root/bot_r3_data.sav", case(lower) clear
gen byte round = 3
gen int  syear = 2005

* Age: 998+ and negative values are missing; 98 and 99 are valid ages.
gen age = q1
replace age = . if age >= 998 | age < 0

* Gender: 1=male, 2=female.
gen byte female = (q101 == 2) if inlist(q101,1,2)

* Residence: 1=urban, 2=rural.
gen byte urban = (urbrur == 1) if inlist(urbrur,1,2)

* Education: Q90 codes 3+ as primary and 5+ as secondary completion.
gen byte educ_prim = (q90 >= 3) if inrange(q90,0,9)
gen byte educ_sec  = (q90 >= 5) if inrange(q90,0,9)

* Voting: 1 voted; codes 2–7 and 9 did not.
gen byte voted = .
replace voted = 1 if q30 == 1
replace voted = 0 if inlist(q30,2,3,4,5,6,7,9)

* Democracy: 3–4 satisfied; 1, 2 and 9 not satisfied.
gen byte satdem = .
replace satdem = 1 if inlist(q47,3,4)
replace satdem = 0 if inlist(q47,1,2,9)

* Alternative measure codes "not a democracy" (0) as dissatisfied.
gen byte satdem_nd0 = satdem
replace satdem_nd0 = 0 if q47 == 0

gen byte tooyoung_self = 0

keep round syear age female urban educ_prim educ_sec voted satdem ///
     satdem_nd0 tooyoung_self
tempfile r3
save `r3'


* R4 (2008; interviews before the 2009 election)
import spss using "$root/bot_r4_data.sav", case(lower) clear
gen byte round = 4
gen int  syear = 2008

* Age: 998+ and negative values are missing.
gen age = q1
replace age = . if age >= 998 | age < 0

* Gender: 1=male, 2=female.
gen byte female = (q101 == 2) if inlist(q101,1,2)

* Residence: urban and semi-urban count as urban.
gen byte urban = inlist(urbrur,1,3) if inlist(urbrur,1,2,3)

* Education: Q89 uses the same thresholds as R3.
gen byte educ_prim = (q89 >= 3) if inrange(q89,0,9)
gen byte educ_sec  = (q89 >= 5) if inrange(q89,0,9)

* Voting: 1 voted; codes 0, 2–6 and 9 did not.
* Code 0 combines "not registered" and "too young."
gen byte voted = .
replace voted = 1 if q23d == 1
replace voted = 0 if inlist(q23d,0,2,3,4,5,6,9)
gen byte tooyoung_self = (q23d == 0)

* Democracy: 3–4 satisfied; 1, 2 and 9 not satisfied.
gen byte satdem = .
replace satdem = 1 if inlist(q43,3,4)
replace satdem = 0 if inlist(q43,1,2,9)

* Alternative measure codes "not a democracy" (0) as dissatisfied.
gen byte satdem_nd0 = satdem
replace satdem_nd0 = 0 if q43 == 0

keep round syear age female urban educ_prim educ_sec voted satdem ///
     satdem_nd0 tooyoung_self
tempfile r4
save `r4'

* R5 (2012; interviews: 30 June–12 July)
import spss using "$root/bot_r5_data_july_2015.sav", case(lower) clear
gen byte round = 5
gen int  syear = 2012

* Age, gender and residence follow the R4 coding.
gen age = q1
replace age = . if age >= 998 | age < 0
gen byte female = (q101 == 2) if inlist(q101,1,2)
gen byte urban  = inlist(urbrur,1,3) if inlist(urbrur,1,2,3)

* Education: Q97 codes 3+ as primary and 5+ as secondary completion.
gen byte educ_prim = (q97 >= 3) if inrange(q97,0,9)
gen byte educ_sec  = (q97 >= 5) if inrange(q97,0,9)

* Voting: 1 voted; codes 0 and 2–9 did not. Code 8 means "too young."
gen byte voted = .
replace voted = 1 if q27 == 1
replace voted = 0 if inlist(q27,0,2,3,4,5,6,7,8,9)
gen byte tooyoung_self = (q27 == 8)

* Democracy: 3–4 satisfied; 1, 2 and 9 not satisfied.
gen byte satdem = .
replace satdem = 1 if inlist(q43,3,4)
replace satdem = 0 if inlist(q43,1,2,9)

* Alternative measure codes "not a democracy" (0) as dissatisfied.
gen byte satdem_nd0 = satdem
replace satdem_nd0 = 0 if q43 == 0

keep round syear age female urban educ_prim educ_sec voted satdem ///
     satdem_nd0 tooyoung_self
tempfile r5
save `r5'


* R7 (2017; interviews: 21 June–5 July)
import spss using "$root/bot_r7_data_eng.sav", case(lower) clear
gen byte round = 7
gen int  syear = 2017

* Age, gender and residence follow the R5 coding.
gen age = q1
replace age = . if age >= 998 | age < 0
gen byte female = (q101 == 2) if inlist(q101,1,2)
gen byte urban  = inlist(urbrur,1,3) if inlist(urbrur,1,2,3)

* Education: valid codes are 0–9; refusals and "don't knows" remain
* missing.
gen byte educ_prim = (q97 >= 3) if inrange(q97,0,9)
gen byte educ_sec  = (q97 >= 5) if inrange(q97,0,9)

* Voting: 1 voted; codes 0 and 2–9 did not. Refusals remain missing.
gen byte voted = .
replace voted = 1 if q22 == 1
replace voted = 0 if inlist(q22,0,2,3,4,5,6,7,8,9)
gen byte tooyoung_self = (q22 == 8)

* Democracy: 3–4 satisfied; 1, 2 and 9 not satisfied.
gen byte satdem = .
replace satdem = 1 if inlist(q36,3,4)
replace satdem = 0 if inlist(q36,1,2,9)

* Alternative measure codes "not a democracy" (0) as dissatisfied.
gen byte satdem_nd0 = satdem
replace satdem_nd0 = 0 if q36 == 0

keep round syear age female urban educ_prim educ_sec voted satdem ///
     satdem_nd0 tooyoung_self
tempfile r7
save `r7'

* Merge survey rounds
use `r1', clear
append using `r3'
append using `r4'
append using `r5'
append using `r7'

count
local n_raw = r(N)
count if missing(age)
local n_noage = r(N)
drop if missing(age)      // Age is required to calculate birth year.

label define roundlbl 1 "R1 (1999)" 3 "R3 (2005)" 4 "R4 (2008)" ///
                      5 "R5 (2012)" 7 "R7 (2017)"
label values round roundlbl

* MEASURE FPE EXPOSURE
gen int yob = syear - age

* Exposure equals primary-school years (ages 6-12) occurring in 1980
* or later.
gen byte years_of_fpe_exposure = yob - 1967
replace years_of_fpe_exposure = 0 if years_of_fpe_exposure < 0
replace years_of_fpe_exposure = 7 if years_of_fpe_exposure > 7
gen intensity = years_of_fpe_exposure/7

* The 1968 cohort is the first with any exposure.
gen int yob_elig_start = 1980 - 12

* Allow separate cohort trends before and after 1968.
gen int ctrend      = yob - yob_elig_start
gen int ctrend_pre  = min(ctrend,0)
gen int ctrend_post = max(ctrend,0)

* Alternative measure: any versus no FPE exposure.
gen byte fpe_any = (yob >= yob_elig_start)

* Keep the required birth cohorts.
count if !inrange(yob,1930,2000)
local n_yob = r(N)
keep if inrange(yob,1930,2000)

* DEFINE VOTING ELIGIBILITY

* Eligible respondents were at least 18 at the previous election.
gen int elec_year = .
replace elec_year = 1999 if round == 1
replace elec_year = 2004 if inlist(round,3,4)
replace elec_year = 2009 if round == 5
replace elec_year = 2014 if round == 7
gen byte eligible = (elec_year - yob >= 18)

* Leave voting missing for respondents who were too young.
replace voted = . if eligible == 0

* Compare self-reported and age-based eligibility.
di _n "=== Self-reported 'too young' against age-based eligibility ==="
tab tooyoung_self eligible if inlist(round,4,5,7), row
gen byte voted_alt = voted
replace voted_alt = . if tooyoung_self == 1

* VALIDATE AND SAVE

* Check key coding rules.
assert inrange(years_of_fpe_exposure,0,7)
assert years_of_fpe_exposure == 0 if yob <= 1967
assert years_of_fpe_exposure == 7 if yob >= 1974
assert missing(voted) if eligible == 0
assert inlist(round,1,3,4,5,7)
count
local n_final = r(N)
di _n "Raw observations                : `n_raw'"
di    "Dropped, age missing            : `n_noage'"
di    "Dropped, yob outside 1930-2000  : `n_yob'"
di    "Final analysis sample           : `n_final'"
label var round                 "Afrobarometer round"
label var syear                 "Survey (fieldwork) year"
local elec_lbl "Most recent national election "
local elec_lbl "`elec_lbl'before the survey"
label var elec_year             "`elec_lbl'"
label var age                   "Age in years"
label var yob                   "Year of birth"
label var female                "Female"
label var urban                 "Urban or semi-urban"
label var educ_prim             "Completed primary or more"
label var educ_sec              "Completed secondary or more"
label var eligible              "Aged 18+ at the most recent election"
label var voted                 "Voted in most recent national election"
local voted_alt_lbl "Voted, self-reported too-young "
local voted_alt_lbl "`voted_alt_lbl'set missing"
label var voted_alt             "`voted_alt_lbl'"
label var satdem                "Satisfied with the way democracy works"
label var satdem_nd0            "Satisfied, 'not a democracy' coded 0"
label var years_of_fpe_exposure "Years of primary school in or after 1980"
label var intensity             "FPE exposure intensity (0-1)"
label var yob_elig_start        "First birth cohort with any FPE exposure"
label var ctrend                "Cohort trend (yob - 1968)"
label var ctrend_pre            "Cohort trend, pre-reform segment"
label var ctrend_post           "Cohort trend, post-reform segment"
label var fpe_any               "Any FPE exposure"
order round syear elec_year age yob female urban educ_prim educ_sec ///
      eligible voted satdem years_of_fpe_exposure intensity ctrend
compress
save "$out/botswana_fpe_harmonised.dta", replace
export delimited using "$out/botswana_fpe_harmonised.csv", replace

* STEP 6: DESCRIPTIVE STATISTICS
di _n "=== Observations by round ==="
tab round

di _n "=== Summary statistics ==="
summarize age yob female urban educ_prim educ_sec voted satdem ///
          years_of_fpe_exposure intensity

di _n "=== Outcome means by round ==="
tabstat educ_prim educ_sec voted satdem, ///
    by(round) stat(mean n) format(%6.3f)

* Group respondents by no, partial or full exposure.
gen byte fpe_grp = 0 if years_of_fpe_exposure == 0
replace  fpe_grp = 1 if inrange(years_of_fpe_exposure,1,6)
replace  fpe_grp = 2 if years_of_fpe_exposure == 7
label define grplbl 0 "None" 1 "Partial" 2 "Full"
label values fpe_grp grplbl
di _n "=== Outcome means by exposure group ==="
tabstat educ_prim educ_sec voted satdem yob, ///
    by(fpe_grp) stat(mean n) format(%6.3f)

* MAIN ANALYSIS

* Linear probability models with cohort trends, round effects and
* clustered SEs.
global X  "female urban"
global TR "ctrend_pre ctrend_post"

local hdr1 "============ MODEL 1: intensity + cohort trends "
local hdr1 "`hdr1'+ round FE ============"
di _n "`hdr1'"
foreach y in educ_prim educ_sec voted satdem {
    di _n "--- `y' ---"
    reg `y' intensity $TR i.round, vce(cluster yob)
    estimates store m1_`y'
}

di _n "============ MODEL 2: adding demographic controls ============"
foreach y in educ_prim educ_sec voted satdem {
    di _n "--- `y' ---"
    reg `y' intensity $TR $X i.round, vce(cluster yob)
    estimates store m2_`y'
}

di _n "=== Main table (Model 2) ==="
estimates table m2_educ_prim m2_educ_sec m2_voted m2_satdem, ///
    keep(intensity ctrend_pre ctrend_post female urban _cons) ///
    b(%9.4f) se stats(N r2)

* ROBUSTNESS CHECKS

* Replace intensity with any exposure.
di _n "============ Binary treatment ============"
foreach y in educ_prim educ_sec voted satdem {
    quietly reg `y' fpe_any $TR $X i.round, vce(cluster yob)
    estimates store m3_`y'
}
estimates table m3_educ_prim m3_educ_sec m3_voted m3_satdem, ///
    keep(fpe_any ctrend_pre ctrend_post) b(%9.4f) se stats(N r2)

* Test progressively narrower cohort windows around the reform.
di _n "============ Cohort-window sensitivity ============"
foreach y in educ_prim educ_sec voted satdem {
    di _n "--- `y' ---"
    foreach w in "1930 2000" "1953 1983" "1958 1978" {
        tokenize `w'
        quietly reg `y' intensity $TR $X i.round ///
            if inrange(yob,`1',`2'), vce(cluster yob)
        di as text "yob `1'-`2': " as result %7.4f _b[intensity] ///
           as text "  (se " as result %6.4f _se[intensity] ///
           as text ")  N = " e(N)
    }
}

* Test false reform dates among unexposed cohorts.
di _n "============ Placebo reforms (yob <= 1967) ============"
preserve
keep if yob <= 1967
foreach fake in 1958 1962 1966 {
    quietly {
        gen byte pl_years = yob - (`fake' - 13)
        replace pl_years = 0 if pl_years < 0
        replace pl_years = 7 if pl_years > 7
        gen pl_int  = pl_years/7
        gen pl_c    = yob - (`fake' - 12)
        gen pl_pre  = min(pl_c,0)
        gen pl_post = max(pl_c,0)
    }
    foreach y in educ_prim educ_sec {
        quietly reg `y' pl_int pl_pre pl_post $X i.round, vce(cluster yob)
        di as text "fake reform `fake', `y': " ///
           as result %7.4f _b[pl_int] ///
           as text "  (se " as result %6.4f _se[pl_int] as text ")"
    }
    drop pl_years pl_int pl_c pl_pre pl_post
}
restore

* Test alternative outcome coding.
local hdr2 "============ 'Not a democracy' coded 0 rather "
local hdr2 "`hdr2'than missing ============"
di _n "`hdr2'"
reg satdem_nd0 intensity $TR $X i.round, vce(cluster yob)

local hdr3 "============ Voting, self-reported too-young "
local hdr3 "`hdr3'set missing ============"
di _n "`hdr3'"
reg voted_alt intensity $TR $X i.round, vce(cluster yob)

local hdr4 "============ Voting, excluding R1 "
local hdr4 "`hdr4'(survey year = election year) ============"
di _n "`hdr4'"
reg voted intensity $TR $X i.round if round != 1, vce(cluster yob)

* Shift assumed school ages and the corresponding first exposed cohort.
di _n "============ School-entry age sensitivity ============"
foreach sched in "5 11" "6 12" "7 13" {
    tokenize `sched'
    local a0 `1'
    local a1 `2'
    local nyrs = `a1' - `a0' + 1
    local first = 1980 - `a1'
    quietly {
        gen byte alt_years = yob - (1979 - `a1')
        replace alt_years = 0 if alt_years < 0
        replace alt_years = `nyrs' if alt_years > `nyrs'
        gen alt_int  = alt_years/`nyrs'
        gen alt_c    = yob - `first'
        gen alt_pre  = min(alt_c,0)
        gen alt_post = max(alt_c,0)
    }
    foreach y in educ_prim educ_sec {
        quietly reg `y' alt_int alt_pre alt_post $X i.round, ///
            vce(cluster yob)
        di as text "ages `a0'-`a1' (first exposed `first'), `y': " ///
           as result %7.4f _b[alt_int] as text "  (se " ///
           as result %6.4f _se[alt_int] as text ")"
    }
    drop alt_years alt_int alt_c alt_pre alt_post
}

* HETEROGENEITY AND MECHANISMS

* Test whether education estimates differ by gender.
di _n "============ FPE x Female ============"
foreach y in educ_prim educ_sec {
    di _n "--- `y' ---"
    reg `y' c.intensity##i.female $TR urban i.round, vce(cluster yob)
}

* Test differences by current residence; interpret as descriptive.
di _n "============ FPE x Urban ============"
foreach y in educ_prim educ_sec {
    di _n "--- `y' ---"
    reg `y' c.intensity##i.urban $TR female i.round, vce(cluster yob)
}

* Compare no, partial and full exposure without imposing linearity.
local hdr5 "============ None / partial / full instead of "
local hdr5 "`hdr5'linear intensity ============"
di _n "`hdr5'"
foreach y in educ_prim educ_sec {
    di _n "--- `y' ---"
    reg `y' ib0.fpe_grp $TR $X i.round, vce(cluster yob)
}

* Add education to civic models as a descriptive check.
di _n "============ Civic outcomes conditioning on education ============"
foreach y in voted satdem {
    di _n "--- `y' ---"
    reg `y' intensity $TR $X educ_prim educ_sec i.round, vce(cluster yob)
}

* EXPORT REGRESSION TABLES

* Write tables to LaTeX and apply conventional significance stars.
capture mkdir "$out/tables"

* Format coefficients, standard errors and significance stars.
capture program drop cellfmt
program define cellfmt, rclass
    args b se df
    local t = abs(`b'/`se')
    local p = 2*ttail(`df',`t')
    local st ""
    if `p' < 0.10 local st "*"
    if `p' < 0.05 local st "**"
    if `p' < 0.01 local st "***"
    if "`st'" != "" local st "\textsuperscript{`st'}"
    return local cell = string(`b',"%5.3f") + "`st'" + " (" + ///
        string(`se',"%5.3f") + ")"
end

* Table 1: main results
file open t1 using "$out/tables/tab_main.tex", write replace
file write t1 "\begin{tabular}{lcccc}" _n "\toprule" _n
file write t1 " & (1) intensity & (2) intensity & " ///
    "(3) fpe\_any & Level among \\" _n
file write t1 " & no adjustments & adjusted & adjusted & " ///
    "the unaffected \\" _n
file write t1 "\midrule" _n
local lab1 "Finished primary school or more"
local lab2 "Finished secondary school or more"
local lab3 "Voted in the last election"
local lab4 "Satisfied with democracy"
local r = 0
foreach y in educ_prim educ_sec voted satdem {
    local ++r
    file write t1 "`lab`r''"
    foreach m in m1 m2 m3 {
        estimates restore `m'_`y'
        local v "intensity"
        if "`m'" == "m3" local v "fpe_any"
        local bb = _b[`v']
        local ss = _se[`v']
        local dd = e(df_r)
        cellfmt `bb' `ss' `dd'
        file write t1 " & " "`r(cell)'"
    }
    quietly summarize `y' if fpe_grp == 0
    file write t1 " & " %5.3f (r(mean)) " \\" _n
}
file write t1 "\bottomrule" _n "\end{tabular}" _n
file close t1

* Table 2: narrower cohort windows
file open t2 using "$out/tables/tab_windows.tex", write replace
file write t2 "\begin{tabular}{lccc}" _n "\toprule" _n
file write t2 ///
    "Estimate for intensity & Born 1930--2000 & " ///
    "Born 1953--1983 & Born 1958--1978 \\" _n
file write t2 "\midrule" _n
local r = 0
foreach y in educ_prim educ_sec voted satdem {
    local ++r
    file write t2 "`lab`r''"
    foreach w in "1930 2000" "1953 1983" "1958 1978" {
        tokenize `w'
        quietly reg `y' intensity $TR $X i.round ///
            if inrange(yob,`1',`2'), ///
            vce(cluster yob)
        local bb = _b[intensity]
        local ss = _se[intensity]
        local dd = e(df_r)
        cellfmt `bb' `ss' `dd'
        file write t2 " & " "`r(cell)'"
    }
    file write t2 " \\" _n
}
file write t2 "\bottomrule" _n "\end{tabular}" _n
file close t2

* Table 3: alternative school ages
file open t3 using "$out/tables/tab_entryage.tex", write replace
file write t3 "\begin{tabular}{lccc}" _n "\toprule" _n
file write t3 " & Ages 5--11 & Ages 6--12 & Ages 7--13 \\" _n
file write t3 " & (first affected 1969) & (1968) & (1967) \\" _n
file write t3 "\midrule" _n
foreach y in educ_prim educ_sec {
    local lab "`lab1'"
    if "`y'" == "educ_sec" local lab "`lab2'"
    file write t3 "`lab'"
    foreach sched in "5 11" "6 12" "7 13" {
        tokenize `sched'
        local a0 `1'
        local a1 `2'
        local nyrs = `a1' - `a0' + 1
        quietly {
            gen byte tt_years = yob - (1979 - `a1')
            replace tt_years = 0 if tt_years < 0
            replace tt_years = `nyrs' if tt_years > `nyrs'
            gen tt_int  = tt_years/`nyrs'
            gen tt_c    = yob - (1980 - `a1')
            gen tt_pre  = min(tt_c,0)
            gen tt_post = max(tt_c,0)
            reg `y' tt_int tt_pre tt_post $X i.round, vce(cluster yob)
        }
        local bb = _b[tt_int]
        local ss = _se[tt_int]
        local dd = e(df_r)
        cellfmt `bb' `ss' `dd'
        file write t3 " & " "`r(cell)'"
        drop tt_years tt_int tt_c tt_pre tt_post
    }
    file write t3 " \\" _n
}
file write t3 "\bottomrule" _n "\end{tabular}" _n
file close t3

* Export the standard table with esttab when available.
capture which esttab
if _rc capture ssc install estout, replace
capture which esttab
if _rc {
    di as text "estout is not installed and could not be downloaded."
    di as text "tab_full.tex was skipped. The three tables above " ///
        "were still written."
}
else {
    esttab m2_educ_prim m2_educ_sec m2_voted m2_satdem ///
        using "$out/tables/tab_full.tex", replace booktabs ///
        keep(intensity ctrend_pre ctrend_post female urban) ///
        coeflabels(intensity "Free schooling, none to all seven years" ///
                   ctrend_pre "Birth-year slope, before 1968" ///
                   ctrend_post "Birth-year slope, after 1968" ///
                   female "Female" urban "Lives in a town") ///
        mtitles("Primary+" "Secondary+" "Voted" "Satisfied") ///
        b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) nonotes ///
        stats(N r2, fmt(0 3) labels("People" "R-squared"))
}

* Export readable PDF copies for review.
putpdf begin, font("Times New Roman", 11)
putpdf paragraph
local table1_title "Table 1. Effect of going from no free schooling "
local table1_title "`table1_title'to all seven years."
putpdf text ("`table1_title'"), bold
putpdf table p1 = (5,5), width(100%) halign(center)
putpdf table p1(1,2) = ("(1) intensity, no adjustments")
putpdf table p1(1,3) = ("(2) intensity, adjusted")
putpdf table p1(1,4) = ("(3) fpe_any, adjusted")
putpdf table p1(1,5) = ("Level among the unaffected")
local r = 0
foreach y in educ_prim educ_sec voted satdem {
    local ++r
    local row = `r' + 1
    putpdf table p1(`row',1) = ("`lab`r''")
    local c = 1
    foreach m in m1 m2 m3 {
        local ++c
        estimates restore `m'_`y'
        local v "intensity"
        if "`m'" == "m3" local v "fpe_any"
        local t = abs(_b[`v']/_se[`v'])
        local p = 2*ttail(e(df_r),`t')
        local st ""
        if `p' < 0.10 local st "*"
        if `p' < 0.05 local st "**"
        if `p' < 0.01 local st "***"
        local cell = string(_b[`v'],"%5.3f") + "`st'" + " (" + ///
            string(_se[`v'],"%5.3f") + ")"
        putpdf table p1(`row',`c') = ("`cell'")
    }
    quietly summarize `y' if fpe_grp == 0
    putpdf table p1(`row',5) = (string(r(mean),"%5.3f"))
}
putpdf paragraph
local pdfnote1 "Stars: *** below 1 percent, ** below 5 percent, "
local pdfnote1 "`pdfnote1'* below 10 percent. Standard errors "
local pdfnote1 "`pdfnote1'in brackets, "
local pdfnote1 "`pdfnote1'grouped by year of birth."
putpdf text ("`pdfnote1'"), font("Times New Roman", 9)
putpdf save "$out/tables/tab_main.pdf", replace

putpdf begin, font("Times New Roman", 11)
putpdf paragraph
local table2_title "Table 2. The same estimate for narrower ranges "
local table2_title "`table2_title'of birth years."
putpdf text ("`table2_title'"), bold
putpdf table p2 = (5,4), width(100%) halign(center)
putpdf table p2(1,2) = ("Born 1930-2000")
putpdf table p2(1,3) = ("Born 1953-1983")
putpdf table p2(1,4) = ("Born 1958-1978")
local r = 0
foreach y in educ_prim educ_sec voted satdem {
    local ++r
    local row = `r' + 1
    putpdf table p2(`row',1) = ("`lab`r''")
    local c = 1
    foreach w in "1930 2000" "1953 1983" "1958 1978" {
        tokenize `w'
        local ++c
        quietly reg `y' intensity $TR $X i.round ///
            if inrange(yob,`1',`2'), ///
            vce(cluster yob)
        local t = abs(_b[intensity]/_se[intensity])
        local p = 2*ttail(e(df_r),`t')
        local st ""
        if `p' < 0.10 local st "*"
        if `p' < 0.05 local st "**"
        if `p' < 0.01 local st "***"
        local cell = string(_b[intensity],"%5.3f") + "`st'" + " (" + ///
            string(_se[intensity],"%5.3f") + ")"
        putpdf table p2(`row',`c') = ("`cell'")
    }
}
putpdf paragraph
local pdfnote2 "Stars: *** below 1 percent, ** below 5 percent, "
local pdfnote2 "`pdfnote2'* below 10 percent."
putpdf text ("`pdfnote2'"), font("Times New Roman", 9)
putpdf save "$out/tables/tab_windows.pdf", replace

putpdf begin, font("Times New Roman", 11)
putpdf paragraph
local table3_title "Table 3. What if children did not start "
local table3_title "`table3_title'school at six."
putpdf text ("`table3_title'"), bold
putpdf table p3 = (3,4), width(100%) halign(center)
putpdf table p3(1,2) = ("Ages 5-11 (first affected 1969)")
putpdf table p3(1,3) = ("Ages 6-12 (1968)")
putpdf table p3(1,4) = ("Ages 7-13 (1967)")
local r = 0
foreach y in educ_prim educ_sec {
    local ++r
    local row = `r' + 1
    putpdf table p3(`row',1) = ("`lab`r''")
    local c = 1
    foreach sched in "5 11" "6 12" "7 13" {
        tokenize `sched'
        local a0 `1'
        local a1 `2'
        local nyrs = `a1' - `a0' + 1
        local ++c
        quietly {
            gen byte pp_years = yob - (1979 - `a1')
            replace pp_years = 0 if pp_years < 0
            replace pp_years = `nyrs' if pp_years > `nyrs'
            gen pp_int  = pp_years/`nyrs'
            gen pp_c    = yob - (1980 - `a1')
            gen pp_pre  = min(pp_c,0)
            gen pp_post = max(pp_c,0)
            reg `y' pp_int pp_pre pp_post $X i.round, vce(cluster yob)
        }
        local t = abs(_b[pp_int]/_se[pp_int])
        local p = 2*ttail(e(df_r),`t')
        local st ""
        if `p' < 0.10 local st "*"
        if `p' < 0.05 local st "**"
        if `p' < 0.01 local st "***"
        local cell = string(_b[pp_int],"%5.3f") + "`st'" + " (" + ///
            string(_se[pp_int],"%5.3f") + ")"
        putpdf table p3(`row',`c') = ("`cell'")
        drop pp_years pp_int pp_c pp_pre pp_post
    }
}
putpdf paragraph
local pdfnote3 "Stars: *** below 1 percent, ** below 5 percent, "
local pdfnote3 "`pdfnote3'* below 10 percent."
putpdf text ("`pdfnote3'"), font("Times New Roman", 9)
putpdf save "$out/tables/tab_entryage.pdf", replace

* FIGURES

* Define a consistent graph style.
capture graph set window fontface "Times New Roman"
global fte_region ///
    graphregion(color(white) lcolor(white) margin(medsmall)) ///
    plotregion(color(white) lcolor(white) margin(medsmall))
global fte_titles ///
    ytitle(, color("82 82 82") size(small)) ///
    xtitle(, color("82 82 82") size(small)) ///
    title(, color(black) size(medium) pos(11) span justification(left)) ///
    note(, color("82 82 82") size(vsmall) span)
global fte_grid ///
    grid glcolor("217 217 217") glwidth(vthin) glpattern(solid) ///
    labcolor("115 115 115") labsize(small) tlcolor(white)
global fte_legend ///
    legend(region(lcolor(white) color(white)) position(6) rows(1) ///
           size(small) symxsize(*.6))

* Plot cohort means; omit cells with fewer than 20 respondents.
preserve
    collapse (mean) educ_prim educ_sec voted satdem ///
        (count) n = age, by(yob)
    keep if n >= 20
    export delimited using "$out/cohort_means.csv", replace

    * Shade partially exposed cohorts and weight markers by cohort size.
    gen byte band_lo = 0
    gen byte band_hi = 1
    gen msz = sqrt(n)/9
    local note "Dashed: first exposed cohort (1968). "
    local note "`note'Dotted: first fully exposed cohort (1974). "
    local note "`note'Marker size is proportional to cohort cell size."
    local voted_title "Voted in the most recent national election, "
    local voted_title "`voted_title'by birth cohort"
    local satdem_title "Satisfied with the way democracy works, "
    local satdem_title "`satdem_title'by birth cohort"
    twoway (rarea band_hi band_lo yob if inrange(yob,1968,1974), ///
                color("239 180 186") lwidth(none)) ///
           (scatter educ_prim yob [aw=n], msymbol(circle) ///
                mcolor("115 115 115%55") ///
                mlcolor(none)) ///
           (lowess educ_prim yob, lwidth(medthick) ///
                lcolor("26 58 107")), ///
        xline(1968, lpattern(dash) lcolor("176 42 55") lwidth(thin)) ///
        xline(1974, lpattern(dot)  lcolor("176 42 55") lwidth(thin)) ///
        ylabel(0(.2)1, angle(horizontal) $fte_grid) ///
        xlabel(1930(10)2000, $fte_grid) ///
        yscale(range(0 1) lcolor(white)) xscale(lcolor(white)) ///
        title("Completed primary or more, by birth cohort") ///
        xtitle("Year of birth") ytitle("Share") ///
        note("`note'") legend(off) $fte_region $fte_titles
    graph export "$out/fig1_primary_by_cohort.png", replace width(2000)
    twoway (rarea band_hi band_lo yob if inrange(yob,1968,1974), ///
                color("239 180 186") lwidth(none)) ///
           (scatter educ_sec yob [aw=n], msymbol(circle) ///
                mcolor("115 115 115%55") ///
                mlcolor(none)) ///
           (lowess educ_sec yob, lwidth(medthick) ///
                lcolor("26 58 107")), ///
        xline(1968, lpattern(dash) lcolor("176 42 55") lwidth(thin)) ///
        xline(1974, lpattern(dot)  lcolor("176 42 55") lwidth(thin)) ///
        ylabel(0(.2)1, angle(horizontal) $fte_grid) ///
        xlabel(1930(10)2000, $fte_grid) ///
        yscale(range(0 1) lcolor(white)) xscale(lcolor(white)) ///
        title("Completed secondary or more, by birth cohort") ///
        xtitle("Year of birth") ytitle("Share") ///
        note("`note'") legend(off) $fte_region $fte_titles
    graph export "$out/fig2_secondary_by_cohort.png", replace width(2000)
    twoway (rarea band_hi band_lo yob if inrange(yob,1968,1974), ///
                color("239 180 186") lwidth(none)) ///
           (scatter voted yob [aw=n], msymbol(circle) ///
                mcolor("115 115 115%55") ///
                mlcolor(none)) ///
           (lowess  voted yob, lwidth(medthick) lcolor("26 58 107")), ///
        xline(1968, lpattern(dash) lcolor("176 42 55") lwidth(thin)) ///
        xline(1974, lpattern(dot)  lcolor("176 42 55") lwidth(thin)) ///
        ylabel(0(.2)1, angle(horizontal) $fte_grid) ///
        xlabel(1930(10)2000, $fte_grid) ///
        yscale(range(0 1) lcolor(white)) xscale(lcolor(white)) ///
        title("`voted_title'") ///
        xtitle("Year of birth") ytitle("Share") ///
        note("`note'") legend(off) $fte_region $fte_titles
    graph export "$out/fig3_voted_by_cohort.png", replace width(2000)
    twoway (rarea band_hi band_lo yob if inrange(yob,1968,1974), ///
                color("239 180 186") lwidth(none)) ///
           (scatter satdem yob [aw=n], msymbol(circle) ///
                mcolor("115 115 115%55") ///
                mlcolor(none)) ///
           (lowess  satdem yob, lwidth(medthick) lcolor("26 58 107")), ///
        xline(1968, lpattern(dash) lcolor("176 42 55") lwidth(thin)) ///
        xline(1974, lpattern(dot)  lcolor("176 42 55") lwidth(thin)) ///
        ylabel(0(.2)1, angle(horizontal) $fte_grid) ///
        xlabel(1930(10)2000, $fte_grid) ///
        yscale(range(0 1) lcolor(white)) xscale(lcolor(white)) ///
        title("`satdem_title'") ///
        xtitle("Year of birth") ytitle("Share") ///
        note("`note'") legend(off) $fte_region $fte_titles
    graph export "$out/fig4_satdem_by_cohort.png", replace width(2000)
restore

* Estimate flexible three-year cohort profiles relative to 1965-1967.
gen int cbin = 1968 + 3*floor((yob-1968)/3)
label var cbin "Birth cohort (3-year bins)"

* Plot coefficients on a numeric axis so the exposure markers align
* correctly.
local profile_note "Adjusted for survey round, sex and urban residence. "
local profile_note "`profile_note'Spikes are 95% confidence intervals. "
local profile_note "`profile_note'Shaded band: cohorts with partial "
local profile_note "`profile_note'exposure, "
local profile_note "`profile_note'between the first exposed cohort "
local profile_note "`profile_note'(1968, dashed) and the first "
local profile_note "`profile_note'fully exposed "
local profile_note "`profile_note'cohort (1974, dotted)."

foreach y in educ_prim educ_sec voted satdem {
    quietly reg `y' ib1965.cbin i.round $X if inrange(yob,1938,1994), ///
        vce(cluster yob)
    local t "Completed primary or more"
    if "`y'" == "educ_sec" local t "Completed secondary or more"
    if "`y'" == "voted" {
        local t "Voted in the most recent national election"
    }
    if "`y'" == "satdem"   local t "Satisfied with the way democracy works"
    preserve
        clear
        * Create one row per three-year cohort bin.
        set obs 19
        gen int    cb  = 1938 + 3*(_n-1)
        gen double est = .
        gen double se  = .
        forvalues r = 1/19 {
            local lev = 1938 + 3*(`r'-1)
            capture replace est = _b[`lev'.cbin] in `r'
            capture replace se  = _se[`lev'.cbin] in `r'
        }
        drop if missing(est)
        sort cb
        gen double lo = est - 1.96*se
        gen double hi = est + 1.96*se

        * Set the shaded band to the plotted confidence-interval range.
        quietly summarize lo
        local ymin = r(min) - 0.03
        quietly summarize hi
        local ymax = r(max) + 0.03
        gen double band_lo = `ymin'
        gen double band_hi = `ymax'
        twoway (rarea band_hi band_lo cb if inrange(cb,1968,1974), ///
                    color("239 180 186") lwidth(none)) ///
               (rspike hi lo cb, lcolor("26 58 107") lwidth(thin)) ///
               (scatter est cb, mcolor("26 58 107") ///
                    msymbol(circle) msize(small)), ///
            yline(0, lcolor("158 158 158") lwidth(thin)) ///
            xline(1968, lpattern(dash) lcolor("176 42 55") ///
                lwidth(medthin)) ///
            xline(1974, lpattern(dot) lcolor("176 42 55") ///
                lwidth(medthin)) ///
            ylabel(, angle(horizontal) $fte_grid) ///
            xlabel(1940(10)1990, $fte_grid) ///
            yscale(range(`ymin' `ymax') lcolor(white)) ///
            xscale(lcolor(white)) ///
            title("`t'") xtitle("Birth cohort (3-year bins)") ///
            ytitle("Difference vs 1965-67 cohort") ///
            note("`profile_note'") ///
            legend(off) $fte_region $fte_titles
        graph export "$out/fig5_cohort_profile_`y'.png", ///
            replace width(2000)
    restore
}
drop cbin

* Plot turnout by cohort separately for each survey round.
local turnout_note "Cells with fewer than 25 respondents omitted. "
local turnout_note "`turnout_note'Dashed line: first exposed "
local turnout_note "`turnout_note'cohort (1968)."

preserve
    keep if !missing(voted)
    gen int yob5 = 5*floor(yob/5)
    collapse (mean) voted (count) n = age, by(round yob5)
    keep if n >= 25

    * Add endpoints so the partial-exposure band spans 1968-1974.
    local r1 = _N + 1
    local r2 = _N + 2
    set obs `r2'
    gen double band_lo = .
    gen double band_hi = .
    replace yob5    = 1968 in `r1'
    replace band_lo = 0    in `r1'
    replace band_hi = 1    in `r1'
    replace yob5    = 1974 in `r2'
    replace band_lo = 0    in `r2'
    replace band_hi = 1    in `r2'
    sort yob5 round
    twoway (rarea band_hi band_lo yob5, ///
                color("239 180 186") lwidth(none)) ///
           (connected voted yob5 if round==1, ///
                lcolor("26 58 107") mcolor("26 58 107") msize(small)) ///
           (connected voted yob5 if round==3, ///
                lcolor("196 121 0") mcolor("196 121 0") msize(small)) ///
           (connected voted yob5 if round==4, ///
                lcolor("31 119 78") mcolor("31 119 78") msize(small)) ///
           (connected voted yob5 if round==5, ///
                lcolor("176 42 55") mcolor("176 42 55") msize(small)) ///
           (connected voted yob5 if round==7, ///
                lcolor("118 88 158") mcolor("118 88 158") ///
                msize(small)), ///
        xline(1968, lpattern(dash) lcolor("176 42 55") lwidth(thin)) ///
        xline(1974, lpattern(dot)  lcolor("176 42 55") lwidth(thin)) ///
        ylabel(0(.2)1, angle(horizontal) $fte_grid) ///
        xlabel(1930(10)1990, $fte_grid) ///
        yscale(range(0 1) lcolor(white)) xscale(lcolor(white)) ///
        title("Turnout by birth cohort, separately by survey round") ///
        xtitle("Birth cohort (5-year bins)") ytitle("Share voting") ///
        note("`turnout_note'") ///
        legend(order(2 "R1 1999" 3 "R3 2005" 4 "R4 2008" ///
                     5 "R5 2012" 6 "R7 2017")) ///
        $fte_region $fte_titles $fte_legend
    graph export "$out/fig6_turnout_by_round.png", replace width(2000)
restore
log close
di "Done. Output in $out"
