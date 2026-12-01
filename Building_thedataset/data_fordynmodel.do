cd "$do"

cap log close
log using "$log/data_fordynmodel.log", text replace


use  "$data/data_readytoreg", clear


gen coh=yob 
recode coh (1979/1980=1)(1981=2) (1982=3) (1983=4) (1984=5) if age==29
replace coh=2 if yob==1982&year==2012&month<=6 & age==29
recode coh (1978/1979=1)(1980=2) (1981=3) (1982=4) (1983=5) if age==30
replace coh=2 if yob==1981&year==2012&month<=6 & age==30



replace coh = . if coh > 10
tab coh, nol


replace age=age-30



 macro def X "gender  mis_edu first_rearn flagwagemis  flagzeroexp"
 macro def X1 "haeduc mhaeduc  hfpexp flagsector mob_reg geo_area mhunc mflowsep hnetjobflow hint_hir  hben_low_lab_costs hben_soc_insur"


 keep $X1 $X row sector firm_size_a15 law92  rob job_spell job_spell_appr job_spell_perm job_spell_perm_sf jspellp_sect yob coh eid wid age year month year_st_date y_unemp  year_st_date_self_emp self_emp month_st_date_self_emp  month_st_date 


keep if age<4
foreach q of numlist 1/3 {
g range`q'=cond(age>=-`q'&age<`q',1,0)

}


foreach q of numlist 0/11 {
local y09=-41
local y10=`y09'+12
local y11=`y10'+12
local y12=`y11'+12
local y13=`y12'+12
local y14=`y13'+12
local y15=`y14'+12
local y16=`y15'+12
local y17=`y16'+12
replace law92=`y09' + `q' if month==1+ `q' & year==2009
foreach a of numlist 10(1) 17 {
replace law92=`y`a'' + `q' if month==1+ `q' & year==20`a'
}
}



g d=coh
recode d (1/2=0) (3/5 = 1) 
label def d 0 "Pre-reform cohorts" 1 "Post-reform cohorts"
label values d d 


tempvar mb_sample
g `mb_sample'=(month>=6&year==2010)
replace `mb_sample'=1 if (year==2011|year==2012|year==2013)
replace `mb_sample'=1 if year==2014&month<=6


g mydinsample=cond((range1==1)&`mb_sample'==1,1,0)
bys wid: egen flagmyds=max(mydinsample)
keep if flagmyds==1




tempvar mymainsample_ITT
g `mymainsample_ITT'=1 if (year==year_st_date|year==year_st_date_self_emp)&`mb_sample'==1&range1==1



g t=1 if age<0 & `mymainsample_ITT'==1
replace t=0 if age>=0 &`mymainsample_ITT'==1


save "$data/data_readytoreg_dynmodel", replace

