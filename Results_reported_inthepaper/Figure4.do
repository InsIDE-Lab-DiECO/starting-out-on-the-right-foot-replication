
***************************************************************************************************************
*                                       Figure 4 and panel (b) of Figure 5                                    *
*                                      Dynamic estimates: ITT effects                                         *
*                                                                                                             *
***************************************************************************************************************
cd "$do"

cap log close
log using "$log/Figure4.log", text replace


use "$data/data_readytoreg_dynmodel", clear


egen clu=group(age yob rob)



cap program drop mydid
	program define mydid, eclass byable(recall) sort prop(mi)
		syntax varlist(numeric ts fv) [if] [in] [, `options' forcing(string)  dependent(string) ref(string) treatment(string)]
		cap drop myfit* 
		/// restricted regression
		reg `dependent'  `ref'    `forcing'   1.`ref'#1.`treatment'  `varlist'  `if', cluster(clu ) 

	end

	

tempvar mb_sample
g `mb_sample'=(month>=6&year==2010)
replace `mb_sample'=1 if (year==2011|year==2012|year==2013)
replace `mb_sample'=1 if year==2014&month<=6
tempvar mymainsample_ITT
g `mymainsample_ITT'=1 if (year==year_st_date|year==year_st_date_self_emp)&`mb_sample'==1&range1==1


sort wid year month 
g mystart=cond((wid[_n]==wid[_n-1]&range1[_n]==1&range1[_n-1]==0)|month==1&year==2010&range1==1|wid[_n]!=wid[_n-1]&wid[_n]==wid[_n+1]&range1==1,1,0)
by wid: g smystart=sum(mystart)


by wid:egen myd=max(d)
replace d=myd if d==.&smystart==1
by wid:egen myt=min(t)
replace t=myt if t==.&smystart==1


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




foreach n of numlist 1/36 {
by wid: g d_`n'=d[_n-`n'] if wid[_n]==wid[_n-`n']&smystart==1
replace d_`n'=. if smystart==0&year==2014&month==12

by wid: g age_`n'=age[_n-`n'] if wid[_n]==wid[_n-`n']&smystart==1
replace age_`n'=. if smystart==0&year==2014&month==12
by wid: g t_`n'=t[_n-`n'] if wid[_n]==wid[_n-`n']&smystart==1
replace t_`n'=. if smystart==0&year==2014&month==12

}


macro def X "gender  mis_edu first_rearn flagwagemis  mis_pes"
 macro def X1 "haeduc mhaeduc  hfpexp flags   mhunc fsep hnet hint  hlabc hben"

local starpyemp=year-year_st_date
local starpysel=year-year_st_date_self_emp
tempvar pstart6
g `pstart6'=1 if (`starpyemp'==1&month_st_date>=6&year_st_date>=2010|`starpysel'==1&month_st_date_self_emp>=6&year_st_date_self_emp>=2010)
tempvar pstart12
g `pstart12'=1 if (`starpyemp'==1&month_st_date<6&year_st_date>=2010|`starpysel'==1&month_st_date_self_emp<6&year_st_date_self_emp>=2010)
tempvar pstart18
g `pstart18'=1 if (`starpyemp'==2&month_st_date>=6&year_st_date>=2010|`starpysel'==2&month_st_date_self_emp>=6&year_st_date_self_emp>=2010)
tempvar pstart24
g `pstart24'=1 if (`starpyemp'==2&month_st_date<6&year_st_date>=2010|`starpysel'==2&month_st_date_self_emp<6&year_st_date_self_emp>=2010)
tempvar pstart30
g `pstart30'=1 if (`starpyemp'==3&month_st_date>=6&year_st_date>=2010|`starpysel'==3&month_st_date_self_emp>=6&year_st_date_self_emp>=2010)
tempvar pstart36
g `pstart36'=1 if (`starpyemp'==3&month_st_date<6&year_st_date>=2010|`starpysel'==3&month_st_date_self_emp<6&year_st_date_self_emp>=2010)





local outcome "pemp_prob emp_prob appr_prob pempsf_prob pempsec_prob self_emp tenure"


foreach o of local outcome {

g dyndid_`o'=.
g lbdyndid_`o'=.
g ubdyndid_`o'=.


mydid i.month i.year i.sector i.rob eid i.row  $X $X1 if `mymainsample_ITT'==1, forcing(age) dependent(`o')  ref(d) treatment(t)
	mat b = e(b)
	local b0 = round((b[1,3]),0.00001)
	mat V = e(V)  
	local se0 = round(sqrt(V[3,3]),0.0001)
	di `b0'
	di `se0'
	local mylb0=`b0'- 2.56*`se0'
di `mylb0'
	local myub0=`b0'+ 2.56*`se0'
di `myub0'
replace dyndid_`o'=`b0' if law92==0
replace lbdyndid_`o'=`mylb0' if law92==0
replace ubdyndid_`o'=`myub0' if law92==0



macro def X "gender  mis_edu first_rearn flagwagemis  mis_pes"
 macro def X1 "haeduc mhaeduc  hfpexp flags   mhunc fsep hnet hint  hlabc hben"

 
foreach i of numlist 1/6 {
local x=6+`i'
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2010&year<2014|year==2010&month>=`x'|year==2014&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`mymainsample_ITT'==1|`pstart6'==1)&`mydsample1_`i''==1&`myrange1_`i''==1



if `i'==1 {

local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==2 {
local j=`i'-1
local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==3 {
local j=`i'-1
local z=`j'-1
local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==4 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==5 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==6 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' "d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}



mydid `dyn`i''  i.month i.year i.sector i.rob eid i.row $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)
if `i'==1 {
lincom 1.d_`i'#1.t_`i' + 1.d#1.t
}

else if `i'==2 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i' + 1.d#1.t+1.d_`j'#1.t_`j'
}

else if `i'==3 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i' + 1.d#1.t + 1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==4 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i' + 1.d#1.t+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}

else if `i'==5 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i' + 1.d#1.t+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}

else if `i'==6 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i' + 1.d#1.t+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}


	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'



}

local dyn6 "d_6 age_6 1.d_6#1.t_6 d_5 age_5 1.d_5#1.t_5 d_4 age_4 1.d_4#1.t_4 d_3 age_3 1.d_3#1.t_3 d_2 age_2 1.d_2#1.t_2 d_1 age_1 1.d_1#1.t_1"


foreach i of numlist 7/12 {
local x=`i'-6
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2011&year<2015|year==2011&month>=`x'|year==2015&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`pstart6'==1|`pstart12'==1)&`mydsample1_`i''==1&`myrange1_`i''==1



if `i'==7 {

local dyn`i' " `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==8 {
local j=`i'-1
local dyn`i' "`dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==9 {
local j=`i'-1
local z=`j'-1
local dyn`i' "`dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==10 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "`dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==11 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' "`dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==12 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' "`dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}



mydid `dyn`i'' i.month i.year i.sector i.rob i.row eid $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)	
local lag6 " 1.d#1.t+ 1.d_1#1.t_1+1.d_2#1.t_2+1.d_3#1.t_3+1.d_4#1.t_4+1.d_5#1.t_5+1.d_6#1.t_6"

if `i'==7 {
lincom 1.d_`i'#1.t_`i' + `lag6'
}
	
else if  `i'==8 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i' + `lag6'+ 1.d_`j'#1.t_`j'
}

else if `i'==9 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i' + `lag6'+ 1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==10 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i' + `lag6'+ 1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}


else if `i'==11 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i' + `lag6'+ 1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}


else if `i'==12 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i' + `lag6'+ 1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}
	
	
	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'

}



local dyn12 "d_7 age_7 1.d_7#1.t_7 d_8 age_8 1.d_8#1.t_8 d_9 age_9 1.d_9#1.t_9 d_10 age_10 1.d_10#1.t_10 d_11 age_11 1.d_11#1.t_11 d_12 age_12 1.d_12#1.t_12"


foreach i of numlist 13/18 {
local x=`i'-6
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2011&year<2015|year==2011&month>=`x'|year==2015&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`pstart6'==1|`pstart12'==1|`pstart18'==1)&`mydsample1_`i''==1&`myrange1_`i''==1

if `i'==13 {

local dyn`i' " `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==14 {
local j=`i'-1
local dyn`i' "`dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==15 {
local j=`i'-1
local z=`j'-1
local dyn`i' "`dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==16 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "`dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==17 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' "`dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==18 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' "`dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}




mydid `dyn`i'' i.month i.year i.sector i.rob eid i.row $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)

local lag12 " 1.d_7#1.t_7+1.d_8#1.t_8+1.d_9#1.t_9+1.d_10#1.t_10+1.d_11#1.t_11+1.d_12#1.t_12"
if `i'==13 {
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'
}

else if  `i'==14 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+1.d_`j'#1.t_`j'
}

else if `i'==15 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==16 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}


else if `i'==17 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}


else if `i'==18 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}

	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'


}


local dyn18 "d_13 age_13 1.d_13#1.t_13 d_14 age_14 1.d_14#1.t_14 d_15 age_15 1.d_15#1.t_15 d_16 age_16 1.d_16#1.t_16 d_17 age_17 1.d_17#1.t_17 d_18 age_18 1.d_18#1.t_18"


foreach i of numlist 19/24 {
local x=`i'-18
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2012&year<2016|year==2012&month>=`x'|year==2016&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`pstart6'==1|`pstart12'==1|`pstart18'==1|`pstart24'==1)&`mydsample1_`i''==1&`myrange1_`i''==1



if `i'==19 {

local dyn`i' " `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==20 {
local j=`i'-1
local dyn`i' " `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==21 {
local j=`i'-1
local z=`j'-1
local dyn`i' " `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==22 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "`dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==23 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' " `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==24 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' " `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}



mydid `dyn`i'' i.month i.year i.sector i.rob eid i.row $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)
local lag18 " 1.d_13#1.t_13+1.d_14#1.t_14+1.d_15#1.t_15+1.d_16#1.t_16+1.d_17#1.t_17+1.d_18#1.t_18"

if `i'==19 {
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'
}

else if  `i'==20 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+1.d_`j'#1.t_`j'
}

else if `i'==21 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==22 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}


else if `i'==23 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}


else if `i'==24 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}
	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'

}

local dyn24 "d_19 age_19 1.d_19#1.t_19 d_20 age_20 1.d_20#1.t_20 d_21 age_21 1.d_21#1.t_21 d_22 age_22 1.d_22#1.t_22 d_23 age_23 1.d_23#1.t_23 d_24 age_24 1.d_24#1.t_24"

foreach i of numlist 25/30 {
local x=`i'-18
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2012&year<2016|year==2012&month>=`x'|year==2016&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`pstart6'==1|`pstart12'==1|`pstart18'==1|`pstart24'==1|`pstart30'==1)&`mydsample1_`i''==1&`myrange1_`i''==1



if `i'==25 {

local dyn`i' " `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==26 {
local j=`i'-1
local dyn`i' " `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==27 {
local j=`i'-1
local z=`j'-1
local dyn`i' " `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==28 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "`dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==29 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' " `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==30 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' " `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}




mydid `dyn`i'' i.month i.year i.sector i.rob eid i.row $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)

local lag24 " 1.d_19#1.t_19+1.d_20#1.t_20+1.d_21#1.t_21+1.d_22#1.t_22+1.d_23#1.t_23+1.d_24#1.t_24"
if `i'==25 {
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'
}

else if  `i'==26 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+1.d_`j'#1.t_`j'
}

else if `i'==27 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==28 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}


else if `i'==29 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}


else if `i'==30 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}

	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'


}


local dyn30 "d_25 age_25 1.d_25#1.t_25 d_26 age_26 1.d_26#1.t_26 d_27 age_27 1.d_27#1.t_27 d_28 age_28 1.d_28#1.t_28 d_29 age_29 1.d_29#1.t_29 d_30 age_30 1.d_30#1.t_30"


foreach i of numlist 31/36 {
local x=`i'-30
tempvar myrange1_`i'
g `myrange1_`i''=range1
replace `myrange1_`i''=1 if range1[_n]==0&range1[_n-`i']==1
tempvar mydsample1_`i'
g `mydsample1_`i''=cond(year>2013&year<2017|year==2013&month>=`x'|year==2017&month<=`x',1,0)
tempvar mymainsample_ITT_`i'
g `mymainsample_ITT_`i''=1 if (year==year_st_date|year==year_st_date_self_emp|`pstart6'==1|`pstart12'==1|`pstart18'==1|`pstart24'==1|`pstart30'==1|`pstart36'==1)&`mydsample1_`i''==1&`myrange1_`i''==1


if `i'==31 {

local dyn`i' " `dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i'"

}

else if  `i'==32 {
local j=`i'-1
local dyn`i' " `dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j'"

}

else if `i'==33 {
local j=`i'-1
local z=`j'-1
local dyn`i' " `dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z'"

}

else if `i'==34 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local dyn`i' "`dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y'"

}


else if `i'==35 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local dyn`i' " `dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' "

}


else if `i'==36 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
local dyn`i' " `dyn30' `dyn24' `dyn18' `dyn12' `dyn6' d_`i' age_`i' 1.d_`i'#1.t_`i' d_`j' age_`j' 1.d_`j'#1.t_`j' d_`z' age_`z' 1.d_`z'#1.t_`z' d_`y' age_`y' 1.d_`y'#1.t_`y' d_`k' age_`k' 1.d_`k'#1.t_`k' d_`s' age_`s' 1.d_`s'#1.t_`s'"

}




mydid `dyn`i'' i.month i.year i.sector i.rob eid i.row $X $X1 if `mymainsample_ITT_`i''==1, forcing(age) dependent(`o')  ref(d) treatment(t)
local lag30 " 1.d_25#1.t_25+1.d_26#1.t_26+1.d_27#1.t_27+1.d_28#1.t_28+1.d_29#1.t_29+1.d_30#1.t_30"

if `i'==31 {
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'
}

else if  `i'==32 {
local j=`i'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'+1.d_`j'#1.t_`j'
}

else if `i'==33 {
local j=`i'-1
local z=`j'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'
}

else if `i'==34 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'
}


else if `i'==35 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'
}


else if `i'==36 {
local j=`i'-1
local z=`j'-1
local y=`z'-1
local k=`y'-1
local s=`k'-1
lincom 1.d_`i'#1.t_`i'+`lag6'+`lag12'+`lag18'+`lag24'+`lag30'+1.d_`j'#1.t_`j'+1.d_`z'#1.t_`z'+1.d_`y'#1.t_`y'+1.d_`k'#1.t_`k'+1.d_`s'#1.t_`s'
}

	local b`i' = round((r(estimate)),0.00001)
	local se`i' = round(r(se),0.0001)
	di `b`i''
	di `se`i''
	local mylb`i'=`b`i''- 2.56*`se`i''
di `mylb`i''
	local myub`i'=`b`i''+ 2.56*`se`i''
di `myub`i''
replace dyndid_`o'=`b`i'' if law92==`i'
replace lbdyndid_`o'=`mylb`i'' if law92==`i'
replace ubdyndid_`o'=`myub`i'' if law92==`i'


}


preserve
collapse (mean) dyndid_`o' lbdyndid_`o' ubdyndid_`o' (count) n = wid, by(law92)
#delimit ;
twoway (rarea lbdyndid_`o' ubdyndid_`o' law92 if law92>=0&law92<37, color(gs14) ) (line dyndid_`o' law92 if law92>=0&law92<37, lcolor(black) lpattern(solid) sort),
	    legend(on order(1 "99% Confidence Intervals" 2 "Estimated Effect") row(1)) 
	    xtitle(Monthly dynamics) xlabel(1(2)36)  ymtick(, nolabels) 
		graphregion(fcolor(white) lcolor(white) ifcolor(white) ilcolor(white)) scheme(s1color) subtitle(, fcolor(white))
yline(0, lwidth(medium) lpattern(solid) lcolor(black)); 
# delimit cr

  graph save "$graphs/dynITT_`o'", replace 

 restore
}

