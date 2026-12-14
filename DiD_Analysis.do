/*=============================================================================
   The Causal Impact of India's 2017 GST Reform on Female Labour Force
   Participation

   MSc Economics and International Financial Economics, University of Warwick
   Author  : Poornaa Ubale
   Data    : PLFS Annual Reports 2017-18 to 2022-23 (MoSPI)
             RBI, State Finances: A Study of Budgets 2016-17, Appendix I
   Method  : Continuous difference-in-differences with state and year fixed
             effects, event study, placebo test
   Software: Stata 17 or later
=============================================================================*/


/*-----------------------------------------------------------------------------
   0. HOUSEKEEPING
-----------------------------------------------------------------------------*/

clear all
set more off
capture log close

* Set this to the folder you cloned the repository into
global root "."

global data    "$root/data"
global results "$root/results"
global figures "$root/figures"

* User-written packages (run once)
foreach pkg in ftools require reghdfe estout coefplot {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}

log using "$results/DiD_Results_rerun.log", replace text


/*-----------------------------------------------------------------------------
   1. LOAD AND PREPARE DATA
   Panel: 30 states x 6 PLFS survey years (2017-18 to 2022-23), N = 180
-----------------------------------------------------------------------------*/

* Treatment intensity: pre-GST sales tax and VAT as % of own tax revenue,
* mean of 2015-16 (RE) and 2016-17 (BE). Source: RBI (2017), Appendix I
import delimited "$data/treatment_intensity_by_state.csv", ///
    varnames(1) clear stringcols(1)
tempfile treat
save `treat'

* Female LFPR panel (see data/README.md for how this file is built)
import excel "$data/India_FLFP_Panel_DiD.xlsx", ///
    sheet("Panel Data (DiD Ready)") cellrange(A4:G184) firstrow clear

* Rename the 7 columns by position to short names
rename (*) (state year_str post flfp covid note source)

merge m:1 state using `treat', assert(match) nogenerate

* Binary treatment: high exposure if at or above 62.5%
gen treat_bin = (treat >= 62.5)

* PLFS years are strings such as "2017-18": use the starting year
gen year = real(substr(year_str, 1, 4))

encode state, gen(state_id)
xtset state_id year

summarize flfp treat post year
tabulate year post


/*-----------------------------------------------------------------------------
   2. MAIN DiD REGRESSIONS

   FLFP_st = a + d (Treat_s x Post_t) + state FE + year FE + e_st

   Treat and Post are absorbed by the fixed effects, so only the
   interaction d is identified. SEs clustered at state level (30 clusters)
-----------------------------------------------------------------------------*/

eststo clear

* (1) Baseline, continuous treatment
eststo m1: reghdfe flfp i.post#c.treat, ///
    absorb(state_id year) vce(cluster state_id)

* (2) Drop the COVID year (2020-21)
eststo m2: reghdfe flfp i.post#c.treat if covid == 0, ///
    absorb(state_id year) vce(cluster state_id)

* (3) Binary treatment
eststo m3: reghdfe flfp i.post#c.treat_bin, ///
    absorb(state_id year) vce(cluster state_id)


/*-----------------------------------------------------------------------------
   3. PLACEBO TEST
   No pre-reform survey year exists, so a false reform date is assigned
   inside the post-reform window: 2021-22, using 2018-19 onward and
   excluding the COVID year (N = 120)
-----------------------------------------------------------------------------*/

preserve
    keep if year >= 2018 & covid == 0
    gen post_placebo = (year >= 2021)
    eststo m4: reghdfe flfp i.post_placebo#c.treat, ///
        absorb(state_id year) vce(cluster state_id)
restore

esttab m1 m2 m3 m4, ///
    b(%9.3f) se(%9.3f) star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Baseline" "Excl. COVID" "Binary" "Placebo") ///
    keep(1.post#c.treat 1.post#c.treat_bin 1.post_placebo#c.treat) ///
    stats(N r2, labels("Observations" "R-squared")) ///
    title("Table 3: DiD estimates, GST exposure and female LFPR")

esttab m1 m2 m3 m4 using "$results/Table3_Main_Results.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("(1) Baseline" "(2) Excl. COVID" "(3) Binary" "(4) Placebo") ///
    keep(1.post#c.treat 1.post#c.treat_bin 1.post_placebo#c.treat) ///
    stats(N r2_a, labels("Observations" "Adjusted R-squared")) ///
    addnotes("Standard errors clustered at state level in parentheses." ///
             "All regressions include state and year fixed effects.") ///
    replace


/*-----------------------------------------------------------------------------
   4. EVENT STUDY (2017-18 is the omitted reference year)
-----------------------------------------------------------------------------*/

forvalues y = 2018/2022 {
    gen year_`y' = (year == `y')
}

eststo es1: reghdfe flfp ///
    c.treat#c.year_2018 c.treat#c.year_2019 c.treat#c.year_2020 ///
    c.treat#c.year_2021 c.treat#c.year_2022, ///
    absorb(state_id year) vce(cluster state_id)

coefplot es1, vertical ///
    yline(0, lcolor(red) lpattern(dash)) ///
    xlabel(1 "2018-19" 2 "2019-20" 3 "2020-21" 4 "2021-22" 5 "2022-23") ///
    xtitle("PLFS survey year (2017-18 omitted)") ///
    ytitle("Treatment x year coefficient") ///
    ciopts(recast(rcap)) msymbol(circle)
graph export "$figures/event_study_stata.png", replace width(1200)


/*-----------------------------------------------------------------------------
   5. SUMMARY STATISTICS
-----------------------------------------------------------------------------*/

tabstat flfp, by(year) stats(mean sd min max) format(%9.2f)
tabstat flfp, by(treat_bin) stats(mean sd n) format(%9.2f)

estpost summarize flfp treat post covid year
esttab using "$results/Summary_Stats.csv", ///
    cells("mean(fmt(%9.2f)) sd(fmt(%9.2f)) min(fmt(%9.2f)) max(fmt(%9.2f)) count(fmt(%9.0f))") ///
    replace


log close
