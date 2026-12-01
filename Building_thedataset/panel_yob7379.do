cd "$do"

cap log close
log using "$log/panel_yob7379.log", text replace





use "$data/mydata", clear
sum wid 
keep if yob<=1979&yob>=1973
sum wid 

sort wid year month
save "$root/mydata_7379", replace



set more off

tab educ

tempvar myeduc
sort wid
egen `myeduc'=max(educ), by(wid)
by wid: replace educ=`myeduc' if educ==0 & `myeduc'>0


set more off
replace job_spell=1 if job_spell==0&month==month_end_date&year==year_end_date&day_end_date>=15
replace job_spell=0 if job_spell==1&month==month_st_date&year==year_st_date&job_exp==0
tempvar flagt0
bys wid start_date: g `flagt0'=end_date-start_date if end_date!=.
replace job_spell=0 if `flagt0'<15


bys wid: replace ch_firm=1 if eid[_n]!=eid[_n-1]&job_spell[_n]==job_spell[_n-1]&job_spell==1
tab ch_firm

bys wid:replace ch_job_same_firm=1 if eid[_n]==eid[_n-1]&job_spell[_n]==job_spell[_n-1]&job_spell==1&dur_job_spell[_n-1]!=dur_job_spell[_n]
tab ch_job_same_firm


/// flag for transition in another sector
/// flag for transition in another region of work
/// flag for transition in another region of residence 
/// flag for transition in another firm
/// flag for transition in another occupation

foreach j of varlist eid sector row tojq {
tempvar flag`j'a
bys wid start_date: egen `flag`j'a'=max(`j')
tempvar flag`j'b
bys wid: gen `flag`j'b'=cond(wid[_n]==wid[_n-1]&`flag`j'a'[_n]!=`flag`j'a'[_n-1],1,0)
tempvar flag`j'
bys wid start_date: egen `flag`j''=max(`flag`j'b')
tab `flag`j''
g flag`j'=`flag`j''
}
label var flagsector "flag for changing sector"
label def flagsector 0 "no" 1 "yes"
label values flagsector flagsector 
label var flageid "flag for changing firm"
label def flageid 0 "no" 1 "yes"
label values flageid flageid 
label var flagrow "flag for changing region of working"
label def flagerow 0 "no" 1 "yes"
label values flagrow flagrow
label var flagtojq "flag for changing occupation"
label def flagtojq 0 "no" 1 "yes"
label values flagtojq flagrowtojq



**************************************************************************************
// permanent jobs                                                                    *
**************************************************************************************
bys wid: replace perm_perm=1 if eid[_n]!=eid[_n-1]&job_spell_perm[_n]==job_spell_perm[_n-1]&job_spell_perm==1
tempvar flagt1
bys wid start_date: egen `flagt1'=max(perm_perm)
bys wid: replace perm_perm=`flagt1' if perm_perm!=`flagt1' & job_spell==1
tab perm_perm


**************************************************************************************
// apprenticeship labour contract                                                    *
**************************************************************************************
replace job_spell_appr=0 if job_spell==0



**************************************************************************************
// temporary labour contract                                                         *
**************************************************************************************
replace job_spell_temp=0 if job_spell==0



***************************************************************************************************************
// probability of separation                                                                                  *
***************************************************************************************************************
tempvar flagt9a
bys wid start_date: gen `flagt9a'=cond(prob_sep==.,1,0)
tempvar flagt10a
bys wid start_date: egen `flagt10a'=max(`flagt9a')
replace prob_sep=. if prob_sep!=.&`flagt10a'==1&month<month_st_date&year==year_st_date
tempvar flagt11a
bys wid: egen `flagt11a'=min(year_st_date)
replace prob_sep=. if prob_sep!=.&month<month_st_date&year==`flagt11a'

replace prob_sep=0 if job_spell==1&(year<year_end_date|year==year_end_date&month<month_end_date)


**************************************************************************
// job experience in days for each job                                   *
**************************************************************************
replace job_exp=(end_date-start_date) if month==month_st_date&month==month_end_date&year==year_st_date&year==year_end_date
replace job_exp=(30-day_st_date) if month==month_st_date&(month!=month_end_date|month==month_end_date&year!=year_end_date)&year==year_st_date&(month==4|month==6|month==9|month==11)
replace job_exp=(31-day_st_date) if month==month_st_date&(month!=month_end_date|month==month_end_date&year!=year_end_date)&year==year_st_date&(month==1|month==3|month==5|month==7|month==8|month==10|month==12)
replace job_exp=(28-day_st_date) if month==month_st_date&(month!=month_end_date|month==month_end_date&year!=year_end_date)&year==year_st_date&(month==2&year!=2012)
replace job_exp=(29-day_st_date) if month==month_st_date&(month!=month_end_date|month==month_end_date&year!=year_end_date)&year==year_st_date&(month==2&year==2012)


*********************************************************************************
// Monthly stock of job experience   (in days)                                  *   
*********************************************************************************
tempvar flagt9
gen `flagt9'=start_date if month_st_date==6&day_st_date==1&year_st_date==2009
tempvar flagt10
bys month year: egen `flagt10'=max(`flagt9') 
tempvar flagt11
gen `flagt11'=`flagt10'-start_date if month==6&year==2009&job_spell==1
replace `flagt11'=0 if `flagt11'==.
tempvar flagt12
gen `flagt12'=job_exp+`flagt11' 
replace `flagt12'=job_exp if month_st_date==6 & year_st_date==2009 
sort wid year month 
by wid (year month): g stock_job_exp=sum(`flagt12')
label var stock_job_exp "Monthly total stock of job experience in days at the end of the month"
label values stock_job_exp stock_job_exp


*********************************************************************************
// Monthly stock of job experience for that labour contract  (in days)          *   
*********************************************************************************
sort wid start_date year month 
by wid start_date (year month): g js_stock_job_exp=sum(`flagt12')
label var js_stock_job_exp "Monthly job specific stock of experience in days at the end of the month"
label values js_stock_job_exp stock_job_exp


set more off
*********************************************************************************
// Monthly total stock of past job experience   (in days)                       *
// pre-determined  to the current job                                           *   
*********************************************************************************
tempvar flagt13
sort wid year month
gen `flagt13'=cond(start_date[_n]!=start_date[_n-1]&wid[_n]==wid[_n-1],1,0)
tempvar flagt14
by wid (year month): gen `flagt14'=sum(`flagt13')
tempvar flagt14a
g `flagt14a'=0 if `flagt14'==0
sort wid year month
replace `flagt14a'=stock_job_exp[_n-1] if `flagt14'[_n]>`flagt14'[_n-1]
sort wid start_date year month
tempvar flagt14b
by wid start_date (year month): egen `flagt14b'=max(`flagt14a')
g past_exp_stock=`flagt14b'
label var past_exp_stock "Stock of past job experience in days at the beginning of the new job"
label values past_exp_stock past_exp_stock

******************************************************************************************************************************************
// duration of no-employment periods in days at the end of the month                                                                     *
******************************************************************************************************************************************
replace no_emp=(30-job_exp) if month==month_st_date&(month==4|month==6|month==9|month==11)
replace no_emp=(31-job_exp) if month==month_st_date&(month==1|month==3|month==5|month==7|month==8|month==10|month==12)
replace no_emp=(28-job_exp) if month==month_st_date&(month==2&year!=2012)
replace no_emp=(29-job_exp) if month==month_st_date&(month==2&year==2012)

**********************************************************************************************************************************
// Monthy total stock of no-employment calculated at the beginning of the new job                                                *   
**********************************************************************************************************************************
tempvar flagt15
gen `flagt15'=`flagt10'-end_date if month==6&year==2009&job_spell==0
replace `flagt15'=0 if (`flagt15'==.|`flagt15'<0)
tempvar flagt16
gen `flagt16'=no_emp+`flagt15' 
sort wid year month 
by wid (year month): g stock_no_emp=sum(`flagt16')
label var stock_no_emp "Stock of no-employment spell in days at the end of the month"
label values stock_no_emp stock_no_emp


tabulate job_spell_appr month_st_date if age==30&year==year_st_date&month==month_st_date, row

table month month_st_date if age==30&year==year_st_date, c(m job_spell_appr) 


drop _*
sort wid month year
save "$root/mydata_7379", replace



