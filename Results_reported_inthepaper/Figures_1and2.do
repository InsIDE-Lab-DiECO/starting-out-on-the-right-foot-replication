*************************************************************************************************************
*     This do file replicates Figures 1 and 2 in the paper                                                  *
*     Age interval 25-35 (calculated as deviation from 30)                                                  *   
*************************************************************************************************************

cd "$do"

cap log close
log using "$log/Figures_1and2.log", text replace


use "$data/data_readytoreg", clear

/// Define cohorts
gen coh=yob 
recode coh (1983/1984=1)(1985=2) (1986=3) (1987=4) (1988=5) if age==25
replace coh=2 if yob==1986&year==2012&month<=6 & age==25
recode coh (1982/1983=1)(1984=2) (1985=3) (1986=4) (1987=5) if age==26
replace coh=2 if yob==1985&year==2012&month<=6 & age==26
recode coh (1981/1982=1)(1983=2) (1984=3) (1985=4) (1986=5) if age==27
replace coh=2 if yob==1984&year==2012&month<=6 & age==27
recode coh (1980/1981=1)(1982=2) (1983=3) (1984=4) (1985=5) if age==28
replace coh=2 if yob==1983&year==2012&month<=6 & age==28
recode coh (1979/1980=1)(1981=2) (1982=3) (1983=4) (1984=5) if age==29
replace coh=2 if yob==1982&year==2012&month<=6 & age==29
recode coh (1978/1979=1)(1980=2) (1981=3) (1982=4) (1983=5) if age==30
replace coh=2 if yob==1981&year==2012&month<=6 & age==30
recode coh (1977/1978=1)(1979=2) (1980=3) (1981=4) (1982=5) if age==31
replace coh=2 if yob==1980&year==2012&month<=6 & age==31
recode coh (1976/1977=1)(1978=2) (1979=3) (1980=4) (1981=5) if age==32
replace coh=2 if yob==1979&year==2012&month<=6 & age==32
recode coh (1975/1976=1)(1977=2) (1978=3) (1979=4) (1980=5) if age==33
replace coh=2 if yob==1978&year==2012&month<=6 & age==33
recode coh (1974/1975=1)(1976=2) (1977=3) (1978=4) (1979=5) if age==34
replace coh=2 if yob==1977&year==2012&month<=6 & age==34
recode coh (1973/1974=1)(1975=2) (1976=3) (1977=4) (1978=5) if age==35
replace coh=2 if yob==1976&year==2012&month<=6 & age==35


replace coh = . if coh > 10

g d=coh
recode d (1/2=0) (3/5 = 1) 
label var d "Law n.92 Reform"
label def d 0 "Pre-reform cohorts" 1 "Post-reform cohorts"
label values d d 

replace age=age-30


tempvar mb_sample
g `mb_sample'=(month>=6&year==2010)
replace `mb_sample'=1 if (year==2011|year==2012|year==2013)
replace `mb_sample'=1 if year==2014&month<=6

//// Static effect: focus on the year when the labour contract starts
tempvar mymainsample_ITT1
g `mymainsample_ITT1'=1 if (year==year_st_date|year==year_st_date_self_emp)&`mb_sample'==1


local if "if d!=."
local if0 "if d==0"
local if1 "if d==1"


local outcome "job_spell job_spell_appr job_spell_perm job_spell_perm_sf jspellp_sect self_emp"

keep if age <6 & `mb_sample'==1
g age2=age*age
g age3=age*age*age
g below=age<0
g up=age>=0



cap program drop Polfit
	program define Polfit, eclass byable(recall) sort prop(mi)
		syntax varlist  [if] [in] [, `options' forcing(string)  dependent(string)]
		reg `dependent' `varlist'  `forcing'  `if', rob
		cap drop fit* 
		predict fitted if e(sample), xb
	end


loc m `"  `"below"' `"up"'  "'
di  `"`m'"'



loc PAR `"   `"ITT1"'  "'

di  `"`PAR'"'
foreach x of local PAR {
table year if `mymainsample_`x''==1, c(count wid)

foreach var of local outcome {
g f_`var'=.
g lb_`var'=.
g ub_`var'=.


foreach i of numlist 0(1)1{
foreach n of local m {
Polfit age2 age3 `if`i'' & `n'==1&`mymainsample_`x''==1, forcing(age) dependent(`var')
g myf_`i'_`n'_`var'=fitted
g fit_`i'_`n'_`var'=.
g se_`i'_`n'_`var'=.
g lb_`i'_`n'_`var'=.
g ub_`i'_`n'_`var'=.

foreach a of numlist -5/5 {		
		lincom _cons+_b[age]*`a' +_b[age2]*`a'*`a' +_b[age3]*`a'*`a'*`a'
		replace fit_`i'_`n'_`var'= abs(r(estimate)) if age==`a'&`n'==1&d==`i'&`mymainsample_`x''==1
		replace se_`i'_`n'_`var' = r(se) if age==`a'&`n'==1&d==`i'&`mymainsample_`x''==1
			// 99% confidence bands
	replace lb_`i'_`n'_`var'  = fit_`i'_`n'_`var'  - 2.56*se_`i'_`n'_`var' if age==`a'&`n'==1&d==`i'&`mymainsample_`x''==1
	replace ub_`i'_`n'_`var'  = fit_`i'_`n'_`var'  + 2.56*se_`i'_`n'_`var' if age==`a'&`n'==1&d==`i'&`mymainsample_`x''==1
}




replace f_`var'=myf_`i'_`n'_`var' if d==`i'&`n'==1&`mymainsample_`x''==1
replace lb_`var'=lb_`i'_`n'_`var' if d==`i'&`n'==1&`mymainsample_`x''==1
replace ub_`var'=ub_`i'_`n'_`var' if d==`i'&`n'==1&`mymainsample_`x''==1
}
}
}
}

foreach x of local PAR {
foreach var of local outcome {

preserve
collapse (mean) `outcome' f_`var' lb_`var' ub_`var'  (count) n = wid `if'&`mymainsample_`x''==1, by(d age)
label var job_spell "Job spell probability"
label var job_spell_perm "Permanent job probability"
label var job_spell_appr "Apprenticeship probability"
label var job_spell_perm_sf "Permanent job probability in the same firm"
label var jspellp_sect "Permanent job probability in the same sector"
	local lab `: var label `var''
	label var `var' "`lab'"

#delimit ;
twoway (rarea lb_`var' ub_`var' age `if0' , color(gs14)  ) (scatter `var' age `if0', lcolor(black) msymbol(Dh) sort) (line f_`var' age `if0', lcolor(black) lpattern(solid) sort)    ///
(rarea lb_`var' ub_`var' age `if1' , color(gs14)  ) (scatter `var' age `if1', lcolor(blue) msymbol(S) sort) (line f_`var' age `if1', lcolor(blue) msymbol(S) sort) , ///
	    legend(on order(2 "Pre Reform Cohorts" 5 "Post Reform Cohorts") row(1)) ///,
	   	    xtitle(Age deviation from 30) xlabel(-5(1)5) ytitle(`lab')    
	   title(Discontinuities in age profile across treatment)  note(Data Source: CICO)
	   graphregion(fcolor(white) lcolor(white) ifcolor(white) ilcolor(white));
# delimit cr
 graph save  "$graphs/Fig_`var'_ITT", replace 
restore
}
}
