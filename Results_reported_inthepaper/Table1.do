***************************************************************************************************************
*                             Table 1: Balancing out covariates                                               *
*                             Difference-in-discontinuity                                                     *
***************************************************************************************************************


cd "$do"

cap log close
log using "$log/Table1.log", text replace

use "$data/data_readytoreg", clear

 macro def X1 " row haeduc mhaeduc  hfpexp flagsector mob_reg geo_area mhunc mflowsep hnetjobflow hint_hir_perm  hben_low_lab_costs hben_soc_insur"
keep $X1 gender rob educ mis_edu past_exp_stock flagzeroexp job_spell job_spell_appr job_spell_perm  yob age year month year_st_date y_unemp year_st_date_self_emp self_emp





tempvar mb_sample
g `mb_sample'=(month>=6&year==2010)
replace `mb_sample'=1 if (year==2011|year==2012|year==2013)
replace `mb_sample'=1 if year==2014&month<=6



tempvar mymainsample_ITT
g `mymainsample_ITT'=1 if (year==year_st_date|year==year_st_date_self_emp)&`mb_sample'==1

keep if `mymainsample_ITT'==1

gen coh=yob 
recode coh (1982/1983=1)(1984=2) (1985=3) (1986=4) (1987=5) if age==26
replace coh=2 if yob==1985&year==2012&month<=6&age==26
recode coh (1981/1982=1)(1983=2) (1984=3) (1985=4) (1986=5) if age==27
replace coh=2 if yob==1984&year==2012&month<=6&age==27
recode coh (1980/1981=1)(1982=2) (1983=3) (1984=4) (1985=5) if age==28
replace coh=2 if yob==1983&year==2012&month<=6&age==28
recode coh (1979/1980=1)(1981=2) (1982=3) (1983=4) (1984=5) if age==29
replace coh=2 if yob==1982&year==2012&month<=6&age==29
recode coh (1978/1979=1)(1980=2) (1981=3) (1982=4) (1983=5) if age==30
replace coh=2 if yob==1981&year==2012&month<=6&age==30
recode coh (1977/1978=1)(1979=2) (1980=3) (1981=4) (1982=5) if age==31
replace coh=2 if yob==1980&year==2012&month<=6&age==31
recode coh (1976/1977=1)(1978=2) (1979=3) (1980=4) (1981=5) if age==32
replace coh=2 if yob==1979&year==2012&month<=6&age==32
recode coh (1975/1976=1)(1977=2) (1978=3) (1979=4) (1980=5) if age==33
replace coh=2 if yob==1978&year==2012&month<=6&age==33
recode coh (1974/1975=1)(1976=2) (1977=3) (1978=4) (1979=5) if age==34
replace coh=2 if yob==1977&year==2012&month<=6&age==34


replace coh = . if coh > 10

replace age=age-30
g age2=age*age
g age3=age2*age
g age4=age3*age


g d=coh
recode d (1/2=0) (3/5 = 1) 
label def d 0 "Pre-reform cohorts" 1 "Post-reform cohorts"
label values d d 


g t=1 if age<0
replace t=0 if age>=0

g age3d=age3*d
g age4d=age4*d


local if "if d!=."
local if0 "if d==0"
local if1 "if d==1"



	egen clu = group(age yob rob)  

keep if age<4
foreach q of numlist 1/3 {
g range`q'=cond(age>=-`q'&age<`q',1,0)
g below`q'=cond(age<0&range`q'==1,1,0)
g up`q'=cond(age>=0&range`q'==1,1,0)

}
rename past_exp_stock pes
rename flagzeroexp mis_pes
rename job_spell emp_prob
rename job_spell_appr appr_prob
rename job_spell_perm pemp_prob
rename flagsector flags
rename hnetjobflow  hnet
rename hint_hir_perm  hint
rename hben_low_lab_costs hlabc
rename hben_soc_insur hben
rename mflowsep fsep




loc PAR `"   `"ITT"'   "'
di  `"`PAR'"'

cap program drop myavc
	program define myavc, eclass byable(recall) sort prop(mi)
		syntax  [if] [in] [, `options' forcing(string)  dependent(string) ref(string) treatment(string)]
		cap drop myfit* 
		/// restricted regression
		reg `dependent' `ref' `treatment' 1.`ref'#1.`treatment'    `if', cluster(clu) 

	end

	cap program drop myavctop
	program define myavctop, eclass byable(recall) sort prop(mi)
		syntax varlist(numeric ts fv) [if] [in] [, `options' forcing(string)  dependent(string) ref(string) treatment(string)]
		/// restricted regression
		reg `dependent' `ref' 1.`ref'#1.`treatment'   `treatment' `varlist' `if', cluster(clu)     
	end

	
	local contr_tinv " gender rob educ mis_edu pes mis_pes row flags mob_reg mhunc fsep hnet hint  hlabc hben"

 
foreach m of local PAR {
foreach n of numlist 1/3 {

foreach v of local contr_tinv {
g mu1_`m'_range`n'_`v'=.
g mu2_`m'_range`n'_`v'=. 
g m1_`m'_r`n'_myf_`v'=.
g m2_`m'_r`n'_myf_`v'=. 
}
}
}

foreach m of local PAR {
foreach v of local contr_tinv {
g diff_`m'_`v'=.
g diff_`m'_myf_`v'=.
}
}



foreach m of local PAR {

foreach n of numlist 1/3 {
foreach v of local contr_tinv {
foreach i of numlist 0/1 {

ttest `v' if range`n'==1&`mymainsample_`m''==1&d==`i', by(below`n')
replace mu1_`m'_range`n'_`v'=r(mu_1) if d==`i'&range`n'==1
replace mu2_`m'_range`n'_`v'=r(mu_2) if d==`i'&range`n'==1
replace diff_`m'_`v'=mu1_`m'_range`n'_`v'-mu2_`m'_range`n'_`v' if d==`i'&range`n'==1
label var diff_`m'_`v' "`v' "
label var `v' ""

}
estpost ttest diff_`m'_`v' if range`n'==1&`mymainsample_`m''==1, by(d)
mat b =e(b)
local l1_`m'_range`n'_`v' = round(b[1,1],0.0001)

estpost ttest `v' if range`n'==1&`mymainsample_`m''==1, by(d) 
mat v=e(se)  
	local l2_`m'_range`n'_`v' = round(v[1,1],0.0001)
	di `l2_`m'_range`n'_`v''	
	local t_`v'_r`n'_`m' =`l1_`m'_range`n'_`v''/`l2_`m'_range`n'_`v''
	di `t_`v'_r`n'_`m''
mat d=e(df_t)	
	local mydf_r`n'_`m'=d[1,1]
di `mydf_r`n'_`m''	
	local mypvalue_`v'_r`n'_`m'=2*ttail(`mydf_r`n'_`m'',abs(`t_`v'_r`n'_`m''))
	di `mypvalue_`v'_r`n'_`m''

if `mypvalue_`v'_r`n'_`m''>0.1   {
local star_`v'_r`n'_`m' ""
}
else if `mypvalue_`v'_r`n'_`m''<=0.1 & `mypvalue_`v'_r`n'_`m''>0.05 {
local star_`v'_r`n'_`m' "^{*}"
}
   else if `mypvalue_`v'_r`n'_`m''<=0.05 & `mypvalue_`v'_r`n'_`m''>0.01 {
local star_`v'_r`n'_`m' "^{**}"
}

 else  {
local star_`v'_r`n'_`m' "^{***}"
}




}

}





foreach n of numlist 1/1 {
foreach c of local contr_tinv {
myavc  if `mymainsample_`m''==1&range`n'==1,  dependent(`c')  ref(d) treatment(t)
predict myfit_`c' if e(sample), xb
sum myfit_`c'
	mat b = e(b)
	mat v = e(V)
	local b1_`c'_r`n'_`m' = round((b[1,3]),0.0001)
	local b2_`c'_r`n'_`m'  = round(sqrt(v[3,3]),0.0001)
di `b1_`c'_r`n'_`m''
di `b2_`c'_r`n'_`m''
	local ft_`c'_r`n'_`m' =`b1_`c'_r`n'_`m''/`b2_`c'_r`n'_`m''
	di `ft_`c'_r`n'_`m''
mat f=e(df_r)	
	local mydff_r`n'_`m'=f[1,1]
di `mydff_r`n'_`m''	
	local mypf_`c'_r`n'_`m'=2*ttail(`mydff_r`n'_`m'',abs(`ft_`c'_r`n'_`m''))
	di `mypf_`c'_r`n'_`m''

	if `mypf_`c'_r`n'_`m''>0.1  {
local starf_`c'_r`n'_`m' ""
}
	
	
else	if `mypf_`c'_r`n'_`m''<=0.1 & `mypf_`c'_r`n'_`m''>0.05 {
local starf_`c'_r`n'_`m' "^{*}"
}
   else if `mypf_`c'_r`n'_`m''<=0.05 & `mypf_`c'_r`n'_`m''>0.01 {
local starf_`c'_r`n'_`m' "^{**}"
}

 else {
local starf_`c'_r`n'_`m' "^{***}"
}



	
	
}
}


foreach n of numlist 2/2 {
foreach c of local contr_tinv {
myavctop age2 age3 age3d if `mymainsample_`m''==1&range`n'==1,  dependent(`c')  ref(d) treatment(t)
predict myfit3_`c' if e(sample), xb
sum myfit3_`c'
	mat b = e(b)
	mat v = e(V)
	local b1_`c'_r`n'_`m' = round((b[1,2]),0.0001)
	local b2_`c'_r`n'_`m'  = round(sqrt(v[2,2]),0.0001)
di `b1_`c'_r`n'_`m''
di `b2_`c'_r`n'_`m''
	local ft_`c'_r`n'_`m' =`b1_`c'_r`n'_`m''/`b2_`c'_r`n'_`m''
	di `ft_`c'_r`n'_`m''
mat f=e(df_r)	
	local mydff_r`n'_`m'=f[1,1]
di `mydff_r`n'_`m''	
	local mypf_`c'_r`n'_`m'=2*ttail(`mydff_r`n'_`m'',abs(`ft_`c'_r`n'_`m''))
	di `mypf_`c'_r`n'_`m''

	if `mypf_`c'_r`n'_`m''>0.1  {
local starf_`c'_r`n'_`m' ""
}
	
	
else	if `mypf_`c'_r`n'_`m''<=0.1 & `mypf_`c'_r`n'_`m''>0.05 {
local starf_`c'_r`n'_`m' "^{*}"
}
   else if `mypf_`c'_r`n'_`m''<=0.05 & `mypf_`c'_r`n'_`m''>0.01 {
local starf_`c'_r`n'_`m' "^{**}"
}

 else {
local starf_`c'_r`n'_`m' "^{***}"
}



	
	
}
}







}

label var gender "Gender"
label var pes "Past experience"
label var mis_edu "Missing education"
label var mis_pes "Missing past exp."
label var emp_prob "Employment prob."
label var appr_prob "Apprenticeship prob."
label var rob "Region of birth"
label var educ "Education"
label var pemp_prob "Perm. Employment prob."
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

tokenize `contr_tinv'
/*	Table	- LaTeX format, to be imported in the file*/	
local opt1	"prehead("\begin{tabular}{lcccc}" \hline \hline " \\ & \multicolumn{4}{c} {\bf Main Sample}  \\ & \multicolumn{2}{c} {\bf Raw data} & \multicolumn{2}{c} {\bf Polynomial fit} \\ \cline{2-5}   & [-1,1] & [-2,2]  & [-1,1] & [-2,2]  \\ \cline{2-5}   &  DiD  &  DiD & DiD & DiD  \\    & (Std. Dev.)  & (Std. Dev.) & (Std. Err.)  & (Std. Err.)  \ \\ " \hline  )"
local opt3 "postfoot(\hline \hline "\end{tabular}")"

estout using "$tables/Table1.tex",  cells(none) eqlabels(none) mlabels(none) collabels(none) replace `opt1' 	

foreach var of local contr_tinv {
	local lab `: var label `var''
	label var `var' "`lab'"
local myest "`lab'& \num{`l1_ITT_range1_`var''}`star_`var'_r1_ITT' & \num{`l1_ITT_range2_`var''}`star_`var'_r2_ITT' & \num{`b1_`var'_r1_ITT'}`starf_`var'_r1_ITT'&\num{`b1_`var'_r2_ITT'}`starf_`var'_r2_ITT' \\ "
local myse " & \num{`l2_ITT_range1_`var''} & \num{`l2_ITT_range2_`var''} & \num{`b2_`var'_r1_ITT'}&\num{`b2_`var'_r2_ITT'} \\ "
estout  using "$tables/Table1.tex", prehead(`myest') cells(none) append  eqlabels(none) mlabels(none) collabels(none)
estout  using "$tables/Table1.tex", prehead( `myse') cells(none)  append  eqlabels(none) mlabels(none) collabels(none)	 
}				
estout using "$tables/Table1.tex" , cells(none) eqlabels(none) mlabels(none) collabels(none) append `opt3'  
