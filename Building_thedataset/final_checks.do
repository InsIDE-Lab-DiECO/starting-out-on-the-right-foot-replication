cd "$do"

cap log close
log using "$log/final_checks.log", text replace




use "$root/mydata_8589", clear


append using "$root/mydata_8084"
append using "$root/mydata_7379"

 macro def X "gender  mis_edu first_rearn ben_low_lab_costs ben_soc_insur int_hir_perm month_flow_sep_emp month_netflows tot_mon_jobs past_exp_stock aver_educ_jspell firm_size_a15"
 macro def X1 "flagsector  geo_area"

 keep wid month year age rob eid $X $X1 yob  job_spell job_spell_appr year_st_date y_unemp sector law92 job_spell_perm row whfi educ month_st_date self_emp



keep if yob>=1973&yob<=1989


table age year



sort wid
save "$data/mydata", replace


use "$root/AUTONOMI_0917_TRIMII",clear
drop gestione*
rename cflav_crip wid
generate start_date_self_emp=date(d_inizio,"DMY") 
generate month_st_date_self_emp=month(start_date_self_emp) 
generate day_st_date_self_emp=day(start_date_self_emp) 
generate year_st_date_self_emp=year(start_date_self_emp) 

generate end_date_self_emp=date(d_fine,"DMY") 
generate month_end_date_self_emp=month(end_date_self_emp) 
generate day_end_date_self_emp=day(end_date_self_emp) 
generate year_end_date_self_emp=year(end_date_self_emp) 

sort wid
merge wid using "$data/mydata"

tab _merge
drop if _merge==1

g self_employ=cond((_merge==3&year==year_st_date_self_emp&month>=month_st_date_self_emp&year<year_end_date_self_emp| ///
_merge==3&year==year_st_date_self_emp&month>=month_st_date_self_emp&year==year_end_date_self_emp&month<month_end_date_self_emp| ///
_merge==3&year>year_st_date_self_emp&year==year_end_date_self_emp&month<month_end_date_self_emp| ///
_merge==3&year>year_st_date_self_emp&(year<year_end_date_self_emp|year_end_date==.)),1,0)

tabulate self_employ y_unemp, row
tabulate self_employ job_spell, row

replace self_emp=self_employ if job_spell==0&self_emp==0

count if _merge==3
drop _merge
tabulate self_emp y_unemp, row
tabulate self_emp job_spell, row


sort wid  year
save "$data/mydata", replace

use "$root/PROF_0917_TRIMII",clear

rename cflav_crip wid

g year=2009 if year_09==1

foreach i of numlist 10(1)14{
replace year=20`i' if year_`i'==1
}

sort wid year
merge wid year using "$data/mydata"

tab _merge

tabulate _merge y_unemp if _merge==3, row
tabulate _merge job_spell if _merge==3, row

drop if _merge==1
drop if _merge==3&job_spell==0
tabulate _merge y_unemp if _merge==3, row
drop if year==.

count if _merge==3
drop _merge
sort wid month year
save "$data/mydata", replace

tempvar dec
g `dec'=cond(whfi==8&(month>=month_end_date&year==year_end_date|year>year_end_date),1,0)
tab `dec'
drop if `dec'==1

tempvar ret
g `ret'=cond(whfi==9&(month>=month_end_date&year==year_end_date&job_spell==0|year>year_end_date&job_spell==0),1,0)
tab `ret'
drop if `ret'==1

 macro def X "gender  mis_edu first_rearn ben_low_lab_costs ben_soc_insur int_hir_perm month_flow_sep_emp month_netflows tot_mon_jobs past_exp_stock aver_educ_jspell firm_size_a15"
 macro def X1 "flagsector  geo_area"

 keep wid month year age rob eid $X $X1 yob  job_spell job_spell_appr year_st_date y_unemp sector law92 job_spell_perm row whfi educ month_st_date self_emp start_date_self_emp month_st_date_self_emp day_st_date_self_emp year_st_date_self_emp end_date_self_emp month_end_date_self_emp day_end_date_self_emp year_end_date_self_emp
 

sort wid month year
save "$data/mydata", replace


use "$data/mydata", clear

local type "low_lab_costs soc_insur"
foreach l of local type {



tempvar aben_`l'
bys age: egen `aben_`l''=pctile(ben_`l'), p(25)
bys age month year: g hben_`l'=1 if ben_`l'>`aben_`l''
replace hben_`l'=0 if ben_`l'<=`aben_`l''
tab hben_`l'

label var hben_`l' "Higher than 25 perc. costs reduction"
label def hben_`l' 0 "no" 1 "yes"
label values hben_`l' hben_`l' 

}

local type "perm"
foreach l of local type {


tempvar aint_hir_`l'
bys age: egen `aint_hir_`l''= pctile(int_hir_`l'), p(25)
bys age month year: g hint_hir_`l'=1 if int_hir_`l'>`aint_hir_`l''
replace hint_hir_`l'=0 if int_hir_`l'<=`aint_hir_`l''
tab hint_hir_`l'

label var hint_hir_`l' "Higher than 25 perc. incentive distribution"
label def hint_hir_`l' 0 "no" 1 "yes"
label values hint_hir_`l' hint_hir_`l' 

tempvar mint_hir_`l'
bys age: egen `mint_hir_`l''= pctile(int_hir_`l'), p(75)
bys age month year: g mhint_hir_`l'=1 if int_hir_`l'>`mint_hir_`l''
replace mhint_hir_`l'=0 if int_hir_`l'<=`mint_hir_`l''
tab mhint_hir_`l'

label var mhint_hir_`l' "Higher than 75 perc. incentive distribution"
label def mhint_hir_`l' 0 "no" 1 "yes"
label values mhint_hir_`l' mhint_hir_`l' 

}

tempvar flowsep
bys age rob: egen `flowsep'=pctile(month_flow_sep_emp), p(25)
bys age month year: g flowsep=1 if month_flow_sep_emp>`flowsep'
replace flowsep=0 if month_flow_sep_emp<=`flowsep'
tab flowsep

label var flowsep "Higher than 25 per. monthly sep. flow"
label def flowsep 0 "no" 1 "yes"
label values flowsep flowsep

tempvar mflowsep
bys age rob: egen `mflowsep'=pctile(month_flow_sep_emp), p(75)
bys age month year: g mflowsep=1 if month_flow_sep_emp>`mflowsep'
replace mflowsep=0 if month_flow_sep_emp<=`mflowsep'
tab mflowsep

label var mflowsep "Higher than 75 per. monthly sep. flow"
label def mflowsep 0 "no" 1 "yes"
label values mflowsep mflowsep



tempvar mnetjobflow
bys age rob: egen `mnetjobflow'=pctile(month_netflows), p(25)
bys age month year: g hnetjobflow=1 if month_netflows>`mnetjobflow'
replace hnetjobflow=0 if month_netflows<=`mnetjobflow'
tab hnetjobflow

label var hnetjobflow "Higher than 25 per. monthly net job flow"
label def hnetjobflow 0 "no" 1 "yes"
label values hnetjobflow hnetjobflow


 tempvar munc
bys age: egen `munc'=pctile(tot_mon_jobs), p(25)
bys age: g mhunc=1 if tot_mon_jobs>`munc'
replace mhunc=0 if tot_mon_jobs<=`munc'
tab mhunc

label var mhunc "Higher n. monthly job spell than 25 perc."
label def mhunc 0 "no" 1 "yes"
label values mhunc mhunc 



replace flagsector=0 if flagsector==.
g mob_reg=(row!=rob)
replace mob_reg=0 if mob_reg==.
tab mob_reg


replace past_exp_stock=0 if past_exp_stock==.
g flagzeroexp=(past_exp_stock==0)
label var flagzeroexp "Zero past experience"
label def flagzeroexp 0 "No" 1 "yes"
label values flagzeroexp flagzeroexp 

replace first_rearn=0 if first_rearn==.
g flagwagemis=(first_rearn==0)
label var flagwagemis "Missing first earnings"
label def flagwagemis 0 "No" 1 "yes"
label values flagwagemis flagwagemis 



tempvar aeduc
bys age: egen `aeduc'=pctile(aver_educ_jspell), p(25)
bys age: g haeduc=1 if educ>`aeduc'
replace haeduc=0 if educ<=`aeduc'
tab haeduc

label def haeduc 0 "lower-equal than 25" 1 "higher than 25"
label values haeduc haeduc 


tempvar maeduc
bys age: egen `maeduc'=pctile(aver_educ_jspell), p(75)
bys age: g mhaeduc=1 if educ>`maeduc'
replace mhaeduc=0 if educ<=`maeduc'
tab mhaeduc

label def mhaeduc 0 "lower-equal than 75" 1 "higher than 75"
label values mhaeduc mhaeduc

replace past_exp_stock=0 if flagzeroexp==1
sum wid past_exp*

 tempvar fapexp
bys age: egen `fapexp'=pctile(past_exp_stock), p(75)
bys age: g hfpexp=1 if past_exp_stock>`fapexp'
replace hfpexp=0 if past_exp_stock<=`fapexp'
tab hfpexp

label var hfpexp "Higher past experience than 75"
label def hfpexp 0 "no" 1 "yes"
label values hfpexp hfpexp 

replace job_spell_perm=1 if job_spell_appr==1

count if self_emp==1 & job_spell==1
replace self_emp=0 if job_spell==1
count if self_emp==0 & job_spell==0 & year>year_st_date_self_emp & year<year_end_date_self_emp
replace self_emp=1 if job_spell==0 & year>year_st_date_self_emp & year<year_end_date_self_emp
count if self_emp==0 & job_spell==0 & year==year_st_date_self_emp & year<year_end_date_self_emp & month>=month_st_date_self_emp
replace self_emp=1 if  job_spell==0 & year==year_st_date_self_emp & year<year_end_date_self_emp & month>=month_st_date_self_emp
count if self_emp==0 & job_spell==0 & year==year_st_date_self_emp & year==year_end_date_self_emp & month>=month_st_date_self_emp & month<=month_end_date_self_emp
replace self_emp=1 if job_spell==0 & year==year_st_date_self_emp & year==year_end_date_self_emp & month>=month_st_date_self_emp & month<=month_end_date_self_emp
count if self_emp==0 & job_spell==0 & year>year_st_date_self_emp & year==year_end_date_self_emp & month<=month_end_date_self_emp
replace self_emp=1 if job_spell==0 & year>year_st_date_self_emp & year==year_end_date_self_emp & month<=month_end_date_self_emp

tab self_emp

 
 sort wid month year
tempvar flag
by wid: g `flag'=cond(eid[_n]==eid[_n-1]&job_spell_perm[_n]==job_spell_perm[_n-1]&job_spell_perm==1,1,0)
g job_spell_perm_sf=`flag'
label var job_spell_perm_sf "Permanent labour contract in the same firm"
label values job_spell_perm_sf job_spell_perm_sf
table job_spell_perm_sf job_spell_perm


tempvar flag1
by wid: g `flag1'=cond(sector[_n]==sector[_n-1]&job_spell_perm[_n]==job_spell_perm[_n-1]&job_spell_perm==1,1,0)
g jspellp_sect=`flag1'
label var jspellp_sect "Permanent labour contract in the same sector"
label values jspellp_sect job_spellp_sect
table jspellp_sect job_spell_perm




 
drop _*

save  "$data/data_readytoreg", replace


