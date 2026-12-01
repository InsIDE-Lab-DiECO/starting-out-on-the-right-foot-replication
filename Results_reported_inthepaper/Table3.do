

***************************************************************************************************************
*                                                  Table 3                                                   *
*                          Permutation test: age 32 versus age 33   +-18 months around june 2010             *
*                                                                                                            *
***************************************************************************************************************
cd "$do"

cap log close
log using "$log/Table3.log", text replace

use "$data/data_readytoreg", clear


gen coh=yob 
recode coh (1980/1981=1)(1982=2) (1983=3) (1984=4) (1985=5) if age==26
replace coh=2 if yob==1983&year==2010&month<=6 & age==26
recode coh (1979/1980=1)(1981=2) (1982=3) (1983=4) (1984=5) if age==27
replace coh=2 if yob==1982&year==2010&month<=6 & age==27
recode coh (1978/1979=1)(1980=2) (1981=3) (1982=4) (1983=5) if age==28
replace coh=2 if yob==1981&year==2010&month<=6 & age==28
recode coh (1977/1978=1)(1979=2) (1980=3) (1981=4) (1982=5) if age==29
replace coh=2 if yob==1980&year==2010&month<=6 & age==29
recode coh (1976/1977=1)(1978=2) (1979=3) (1980=4) (1981=5) if age==30
replace coh=2 if yob==1979&year==2010&month<=6 & age==30
recode coh (1975/1976=1)(1977=2) (1978=3) (1979=4) (1980=5) if age==31
replace coh=2 if yob==1978&year==2010&month<=6 & age==31
recode coh (1974/1975=1)(1976=2) (1977=3) (1978=4) (1979=5) if age==32
replace coh=2 if yob==1977&year==2010&month<=6 & age==32
recode coh (1973/1974=1)(1975=2) (1976=3) (1977=4) (1978=5) if age==33
replace coh=2 if yob==1976&year==2010&month<=6 & age==33


replace coh = . if coh > 10
tab coh, nol


replace age=age-33

/// drop this 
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

/// stop here

 macro def X "gender  mis_edu first_rearn flagwagemis  flagzeroexp"
 macro def X1 "haeduc mhaeduc  hfpexp flagsector mob_reg geo_area mhunc mflowsep hnetjobflow hint_hir  hben_low_lab_costs hben_soc_insur"



 keep $X1 $X row sector firm_size_a15 law92 rob job_spell job_spell_appr job_spell_perm job_spell_perm_sf jspellp_sect yob coh eid wid age year month year_st_date y_unemp  year_st_date_self_emp self_emp month_st_date 


keep if age<4
foreach q of numlist 1/3 {
g range`q'=cond(age>=-`q'&age<`q',1,0)
g below`q'=cond(age<0&range`q'==1,1,0)
g up`q'=cond(age>=0&range`q'==1,1,0)

}




keep if (range1==1)

g d=coh
recode d (1/2=0) (3/5 = 1) 
label def d 0 "Pre-reform cohorts" 1 "Post-reform cohorts"
label values d d 


label var mis_edu "Missing education"


rename flagzeroexp mis_pes
rename job_spell emp_prob
rename job_spell_appr appr_prob
rename job_spell_perm pemp_prob
rename job_spell_perm_sf pempsf_prob
rename jspellp_sect pempsec_prob
rename flagsector flags
rename hnetjobflow  hnet
rename hint_hir_perm  hint
rename hben_low_lab_costs hlabc
rename hben_soc_insur hben
rename mflowsep fsep



tempvar mb_sample
g `mb_sample'=1 if (year==2009|year==2010|year==2011)



tempvar mymainsample_ITT
g `mymainsample_ITT'=1 if (year==year_st_date|year==year_st_date_self_emp)&`mb_sample'==1&range1==1
keep if `mymainsample_ITT'==1


local if "if d!=."
local if0 "if d==0"
local if1 "if d==1"

egen clu=group(age yob rob)



g t=1 if age<0
replace t=0 if age>=0

label var gender "Gender"
label var mis_edu "Missing education"
label var mis_pes "Missing past exp."
label var emp_prob "Employment prob."
label var appr_prob "Apprenticeship prob."
label var rob "Region of birth"
label var pemp_prob "Perm. Employment prob."
label var pempsf_prob "Perm. Empl. same firm prob."
label var pempsec_prob "Perm. Empl. same sector prob."
label var row "Region of work"
label var flags "Changing sector"
label var mob_reg "Regional mobility"
label var mhunc "Higher 25 per. monthly job spells"
label var fsep "Higher 25 per. monthly sep. flows"
label var hnet "Higher 25 per. monthly net job flows"
label var hint "Higher 25 perc. hiring incentive"
label var hlabc "Higher than 25 perc. costs reduction"
label var hben "Higher than 25 perc. soc. insurance benefits"
label var self_emp "Self employment"

cap program drop mydid
	program define mydid, eclass byable(recall) sort prop(mi)
		syntax varlist(numeric ts fv) [if] [in] [, `options' forcing(string)  dependent(string) ref(string) treatment(string)]
		cap drop myfit* 
		/// restricted regression
		reg `dependent' `ref' `treatment' 1.`ref'#1.`treatment'    `varlist' `if', cluster(clu)     

	end

	
	
	cap program drop mydidnocov
	program define mydidnocov, eclass byable(recall) sort prop(mi)
		syntax [if] [in] [, `options' forcing(string)  dependent(string) ref(string) treatment(string)]
		cap drop myfit* 
		/// restricted regression
		reg `dependent'  `ref'    `treatment'   1.`ref'#1.`treatment'    `if', cluster(clu ) 

	end




local outcome "emp_prob appr_prob pemp_prob pempsf_prob pempsec_prob self_emp"


foreach o of local outcome {

mydidnocov  if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b3`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se2`o' = round(sqrt(V[3,3]),0.0001)
	di `b3`o''
	di `se2`o''
	local t3`o' =`b3`o''/`se2`o''
	di `t3`o''
	local mydf1=e(N)-1
di `mydf1'	
	local mypvalue1`o'=2*ttail(`mydf1',abs(`t3`o''))
	di `mypvalue1`o''

if `mypvalue1`o''>0.1   {
local star1`o' ""
}
else if `mypvalue1`o''<=0.1 & `mypvalue1`o''>0.05 {
local star1`o' "^{*}"
}
   else if `mypvalue1`o''<=0.05 & `mypvalue1`o''>0.01 {
local star1`o' "^{**}"
}

 else  {
local star1`o' "^{***}"
}

	
mydid i.month i.year  if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b4`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se3`o' = round(sqrt(V[3,3]),0.0001)
	di `b4`o''
	di `se3`o''
	local t4`o' =`b4`o''/`se3`o''
	di `t4`o''
	local mydf2=e(N)-1
di `mydf2'	
	local mypvalue2`o'=2*ttail(`mydf2',abs(`t4`o''))
	di `mypvalue2`o''

if `mypvalue2`o''>0.1   {
local star2`o' ""
}
else if `mypvalue2`o''<=0.1 & `mypvalue2`o''>0.05 {
local star2`o' "^{*}"
}
   else if `mypvalue2`o''<=0.05 & `mypvalue2`o''>0.01 {
local star2`o' "^{**}"
}

 else  {
local star2`o' "^{***}"
}



mydid i.month i.year i.sector if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b5`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se4`o' = round(sqrt(V[3,3]),0.0001)
	di `b5`o''
	di `se4`o''
	local t5`o' =`b5`o''/`se4`o''
	di `t5`o''
local mydf3=e(N)-1
di `mydf3'	
	local mypvalue3`o'=2*ttail(`mydf3',abs(`t5`o''))
	di `mypvalue3`o''

if `mypvalue3`o''>0.1   {
local star3`o' ""
}
else if `mypvalue3`o''<=0.1 & `mypvalue3`o''>0.05 {
local star3`o' "^{*}"
}
   else if `mypvalue3`o''<=0.05 & `mypvalue3`o''>0.01 {
local star3`o' "^{**}"
}

 else  {
local star3`o' "^{***}"
}

mydid i.month i.year i.sector i.rob if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b6`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se5`o' = round(sqrt(V[3,3]),0.0001)
	di `b6`o''
	di `se5`o''
	local t6`o' =`b6`o''/`se5`o''
	di `t6`o''
local mydf4=e(N)-1
di `mydf4'	
	local mypvalue4`o'=2*ttail(`mydf4',abs(`t6`o''))
	di `mypvalue4`o''

if `mypvalue4`o''>0.1   {
local star4`o' ""
}
else if `mypvalue4`o''<=0.1 & `mypvalue4`o''>0.05 {
local star4`o' "^{*}"
}
   else if `mypvalue4`o''<=0.05 & `mypvalue4`o''>0.01 {
local star4`o' "^{**}"
}

 else  {
local star4`o' "^{***}"
}

mydid i.month i.year i.sector i.rob eid if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b7`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se6`o' = round(sqrt(V[3,3]),0.0001)
	di `b7`o''
	di `se6`o''
	local t7`o' =`b7`o''/`se6`o''
	di `t7`o''
local mydf5=e(N)-1
di `mydf5'	
	local mypvalue5`o'=2*ttail(`mydf5',abs(`t7`o''))
	di `mypvalue5`o''

if `mypvalue5`o''>0.1   {
local star5`o' ""
}
else if `mypvalue5`o''<=0.1 & `mypvalue5`o''>0.05 {
local star5`o' "^{*}"
}
   else if `mypvalue5`o''<=0.05 & `mypvalue5`o''>0.01 {
local star5`o' "^{**}"
}

 else  {
local star5`o' "^{***}"
}

 macro def X "gender  mis_edu first_rearn flagwagemis  mis_pes"
mydid i.month i.year i.sector i.rob eid  $X if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b8`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se7`o' = round(sqrt(V[3,3]),0.0001)
	di `b8`o''
	di `se7`o''
	local t8`o' =`b8`o''/`se7`o''
	di `t8`o''
local mydf6=e(N)-1
di `mydf6'	
	local mypvalue6`o'=2*ttail(`mydf6',abs(`t8`o''))
	di `mypvalue6`o''

if `mypvalue6`o''>0.1   {
local star6`o' ""
}
else if `mypvalue6`o''<=0.1 & `mypvalue6`o''>0.05 {
local star6`o' "^{*}"
}
   else if `mypvalue6`o''<=0.05 & `mypvalue6`o''>0.01 {
local star6`o' "^{**}"
}

 else  {
local star6`o' "^{***}"
}


 macro def X1 "haeduc mhaeduc  hfpexp flags   mhunc fsep hnet hint  hlabc hben"
eststo cov_`o': mydid i.month i.year i.sector i.rob eid i.row  $X $X1 if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b9`o' = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se8`o' = round(sqrt(V[3,3]),0.0001)
	di `b9`o''
	di `se8`o''
	local t9`o' =`b9`o''/`se8`o''
	di `t9`o''
local mydf7=e(N)-1
di `mydf7'	
	local mypvalue7`o'=2*ttail(`mydf7',abs(`t9`o''))
	di `mypvalue7`o''

if `mypvalue7`o''>0.1   {
local star7`o' ""
}
else if `mypvalue7`o''<=0.1 & `mypvalue7`o''>0.05 {
local star7`o' "^{*}"
}
   else if `mypvalue7`o''<=0.05 & `mypvalue7`o''>0.01 {
local star7`o' "^{**}"
}

 else  {
local star7`o' "^{***}"
}
}

local myoutcome "emp_prob appr_prob pemp_prob pempsf_prob pempsec_prob self_emp"

tokenize `myoutcome'

foreach var of local myoutcome {
	local lab `: var label `var''
	label var `var' "`lab'"
local myest_`var' "`lab' & `b3`var''`star1`var'' & `b4`var''`star2`var''& `b5`var''`star3`var'' & `b6`var''`star4`var''& `b7`var''`star5`var''& `b8`var''`star6`var''& `b9`var''`star7`var'' \\ "
local myse_`var' "& `se2`var'' & `se3`var'' & `se4`var'' & `se5`var'' &`se6`var'' & `se7`var'' & `se8`var''\\ "
}

local outc "emp_prob appr_prob pemp_prob pempsf_prob pempsec_prob self_emp"

 local opt1	"prehead("\begin{tabular}{lccccccc}" \hline \hline " & \multicolumn{7}{c}{\bf All sample} \\ \cline{2-8} &  (1) & (2) & (3) & (4) & (5) &(6) & (7) \\ " \hline  )"
local opt3 "postfoot(\hline \hline "\end{tabular}")"

estout using "$tables/Table3.tex",  cells(none) eqlabels(none) mlabels(none) collabels(none) replace `opt1'  
foreach o of local outc {
estout using "$tables/Table3.tex", prehead( `myest_`o'' ) cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead( `myse_`o'' ) cells(none) eqlabels(none) mlabels(none) collabels(none) append
}
estout using "$tables/Table3.tex", prehead( \hline "Time fixed effect & NO & YES & YES  & YES & YES & YES & YES\\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead(  "Sector fixed effect & NO & NO & YES & YES & YES & YES &YES \\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead(  "Region of birth fixed effect & NO & NO & NO & YES & YES & YES & YES\\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead(  "Firm fixed effect & NO & NO & NO & NO & YES & YES &YES  \\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead(  "Time invariant covariates & NO & NO & NO & NO & NO & YES&YES \\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", prehead(  "Time varying covariates & NO & NO & NO & NO & NO & NO&YES \\ ") cells(none) eqlabels(none) mlabels(none) collabels(none) append
estout using "$tables/Table3.tex", cells(none) eqlabels(none) mlabels(none) collabels(none) append `opt3' 	

