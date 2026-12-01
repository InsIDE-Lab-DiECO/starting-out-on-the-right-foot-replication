
cd "$do"

cap log close
log using "$log/monthly_dataset.log", text replace


use "$data/RETR_0917_TRIMII",clear
*****************************************
// 1) RECODE DATES AND SECTOR (2 digit)
*****************************************
generate start_date=date(rapporto_datainizio,"YMD") 
generate month_st_date=month(start_date) 
generate day_st_date=day(start_date) 
generate year_st_date=year(start_date) 

generate end_date=date(dtcessazione,"YMD") 
generate month_end_date=month(end_date) 
generate day_end_date=day(end_date) 
generate year_end_date=year(end_date) 

gen sect=real(substr(codsettore,1,2))

gen tojq=real(substr(codqualificaprofessionale,1,2))


*****************************************
// 2) RENAME VARIABLES
*****************************************
rename cfdatore_crip eid
rename cflavoratore_crip wid
rename annonascita yob
rename codgenere gender
rename regione_nascita rob
rename codcittadinanza cit
rename codtitolostudio educ
rename codregionedomicilio ror
rename codregionelavoro row
rename codtipoorario tot
rename codccnl tnlc
rename codagevolazione tob
rename idsociolavoratore moc
rename codmotivocessazioneco whfi
replace whfi=99 if whfi==.
rename tipodip_inps inps_tow
rename retrmese_inps first_earn





****************************************************************************************
// 3) CREATE DATASET OVER TIME:                                                        *
// conditional on having at least one job in the observed period                       *
// individuals could have unemployment periods                             			   *      
// individuals could have more than one job  (even overlapping)                        *                                           
****************************************************************************************


foreach k of numlist 2009(1)2017 { 

tempfile mydata_`k'
save "`mydata'_`k'",replace
g mysample_`k'=1 if year_st_date<=`k'
keep if mysample_`k'==1
g year=`k'
g month=.
forvalues m=1(1)12{
g mysample_`m'=1 if month_st_date==`m'
replace month=`m' 
sort wid year month
tempfile id_`m'_`k'
sa "`id_`m'_`k''", replace
}
sort wid year month

use "`mydata'_`k'", clear
forvalues m=1(1)12{
append using "`id_`m'_`k''"
}


***************************************************************************
// 4) CHECKS ON THE DATA:                                                 *
// retain all the jobs in that year                                       *
// retain the latest job (up to the new one) when unemployed              *
***************************************************************************

drop if year==.

g age=year-yob-1
 

*****************************************************************
// keep those who are unemployed  in that year                  *
*****************************************************************
tempvar flag2 
bys wid year month: g `flag2'=cond(year_end_date<year,1,0)
tab `flag2' 
tempvar flag3
bys wid year month: egen `flag3'=count(`flag2')
tab `flag3' 
tempvar flag4
bys wid year month: egen `flag4'=count(year_st_date)
tab `flag4' 
tempvar flag5
bys wid year month: g `flag5'=cond(`flag4'==`flag3'&year_end_date<year,1,0)
tab `flag5' 
tempvar flag6
bys wid year month: egen `flag6'=min(`flag5')
g y_unemp=(`flag6')
label var y_unemp "unemployed in a given year"

*************************************************************************
// drop those who ended the job before that year                        *
*************************************************************************
drop if year_end_date<year & y_unemp==0

sort wid year month end_date
tempvar flag7
bys wid year month: g `flag7'=cond(y_unemp==1,_n,0)
tab `flag7'
************************************************************************************************
// keep only the latest job if the individual has not any job in that year                     *
************************************************************************************************
sort wid year month end_date
tempvar flag1
bys wid year month: egen `flag1'=max(end_date)
tempvar flag8
bys wid year month: gen `flag8'=cond(end_date==`flag1'&`flag7'>1,1,0)
drop if `flag8'==0 & y_unemp==1


sort wid year month start_date
tempvar flag9
bys wid year month: gen `flag9'=cond(month<month_st_date&month[_n]==month[_n-1]&year==year_st_date,1,0)
drop if `flag9'==1


// label variables
label var start_date " starting date of job spell"
label var end_date " ending date of job spell"
label var eid " employer identification number"
label var wid " worker identification number"
label var yob " year of birth"
label var gender " gender"
label def gender 1 "male" 2 "female" 
label values gender gender
label var rob " region of birth"
label def rob 1 "ABR" 2 "BAS" 3 "BOLZ" 4 "CAL" 5"CAM" 6"ER" 7 "FVG" 8 "LAZ" 9 "LIG" 10 "LOM" 11 "MAR" ///
	12 "MOL" 13 "PIE" 14 "PUG" 15 "SAR" 16 "SIC" 17 "TOS" 18 "TREN" 19 "UMB" 20 "VdA" 21 "VEN" 99 "Abroad"
label values rob rob
label var cit " citizenship" 
label def cit 1 "Italian" 2 "EU country" 3 "no EU country" 9 "missing"
label value cit cit 
label var ror " region of residence"
label def ror 0 "missing" 1 "ABR" 2 "BAS" 3 "BOLZ" 4 "CAL" 5"CAM" 6"ER" 7 "FVG" 8 "LAZ" 9 "LIG" 10 "LOM" 11 "MAR" ///
	12 "MOL" 13 "PIE" 14 "PUG" 15 "SAR" 16 "SIC" 17 "TOS" 18 "TREN" 19 "UMB" 20 "VdA" 21 "VEN" 99 "Abroad"
label values ror ror
label var row " region of work"
label def row 0 "missing" 1 "ABR" 2 "BAS" 3 "BOLZ" 4 "CAL" 5"CAM" 6"ER" 7 "FVG" 8 "LAZ" 9 "LIG" 10 "LOM" 11 "MAR" ///
	12 "MOL" 13 "PIE" 14 "PUG" 15 "SAR" 16 "SIC" 17 "TOS" 18 "TREN" 19 "UMB" 20 "VdA" 21 "VEN" 99 "Abroad"
label values row row
label var sect "job sector"
label values sect sect
label var tot "type of job contract time"
label def tot 9 "missing" 1 "full time" 2 "horizontal part-time job" 3 "vertical part time job" 4 "mixed part-time job" 5"undefined" 
label values tot tot
label var tojq "type of job professional qualification"
label var tnlc "type of national labour contract"
label values tnlc tnlc
label var tob "type of benefit"
label values tob tob
label var moc "member of the corporate"
label def moc 2 "no" 1 "yes" 
label values moc moc
label var whfi "why fired"
label def whfi 99 "missing" 1 "individual" 2 "collective" 3 "resignation" 4 "resignation (giusta causa)" 5 "resignation trial period" 6 "stop at trial period" ///
     7 "new contract period" 8 "death" 9 "retirement" 10 "other" 11 "giusta causa" 12 "firing agreement" 13 "giust. motivo ogget." 14 "giust. motivo sogget."  ///
   15 "forfeiture of job term" 16 "closing down" 19 "giusta causa job training period" 20 "giustificato motivo on the job training period"  21 "resignation job training period" ///
	253 "new contract" 254 "end of contract period" 22 "recess"   
label values whfi whfi
label var inps_tow "type of worker: INPS classification"
label def inps_tow 0 "unmerged" 1 "dependent worker" 2 "blue collar: agriculture" 3 "housing sector" 
label values inps_tow inps_tow
label var first_earn "salary earned at hiring (first month)"
label values first_earn first_earn
set more off
rename codtipocontratto tcon
label def tcon 99 "missing" 1 "permj" 2 "tempj" 3 "tempjl" 4 "apprent: 196/97" 5 "apprent: completing education" 6 "professional apprenticeship" ///
7 "apprenticeship: diploma" 8 "formazione lavoro (pub.)" 9 "inserimento lavorativo" 10 "lavoro domestico: perm." 11 "lavoro domestico: temp." ///
12 "lavoro intermittente: perm." 13"lavoro intermittente: temp." 14 "lavoro interinale (somministrazione): perm." 15 "lavoro interinale (somministrazione): temp." 16 "lavoro ripartito: perm." ///
17 "lavoro domicilio: perm." 18"lavoro a domicilio: temp." 19 "lavoro a progetto (cococo)" 20 "lavoro occasionale" 24 "lavoro marittimo: perm."  ///
25 "lavoro marittimo: temp." 26 "lavoro nello spettacolo: perm." 27 "lavoro nello spettacolo: temp." 28 "lavoro in agricoltura: temp." 29 "public administration: perm." ///
30 "public administration: temp." 31 "associazione in partecipazione: perm." 32 "associazione in partecipazione: temp." 33 "lavoro ripartito: temp." 34 "contratto di agenzia: perm."  ///
35 "contratto di agenzia: temp." 37 "lavoro autonomo spettacolo" 45 "apprenticeship: qualifica professionale" 46 "apprenticeship: professionalizzante" 47 "apprenticeship: alta formazione" ///
48 "apprenticeship: qualifica professionale, mobilita'" 49 "apprenticeship: professionalizzante, mobilita'" 50 "apprenticeship: alta formazione, mobilita'" 51 "apprenticeship: professionalizzante, stagionali" ///
52 "lavoro domestico perm." 53 "lavoro domestico temp." 54 "lavoro ripartito perm." 55 "lavoro ripartito temp." 56 "lavoro a domicilio perm." 57 "lavoro a domicilio temp." 58 "lavoro intermittente perm." ///
59 "lavoro intermittente temp." 60 "contratto di agenzia perm." 61 "contratto di agenzia temp." 62 "associazione in partecipazione perm." 63 "associazione in partecipazione temp." 
label values tcon tcon 

*************************************************************
/// the sector of activity                                  *
*************************************************************

g sector=1 if sect>=1 & sect<5
replace sector=2 if (sect>=5 & sect<10| sect>=35 & sect<40)
replace sector=3 if (sect>=10 & sect<35)
replace sector=4 if (sect>=40 & sect<45)
replace sector=5 if (sect>=45 & sect<58)
replace sector=6 if (sect>=58 & sect<64)
replace sector=7 if (sect>=64 & sect<68)
replace sector=8 if (sect==68)
replace sector=9 if (sect>=69 & sect<72)
replace sector=10 if (sect>=72 & sect<84)
replace sector=11 if (sect>=84 & sect<90)
replace sector=12 if sect>=90

label var sector "sector of activity sns/isic 12 categories"
label def sector 1 "agric" 2 "extr" 3 "manuf" 4 "build" ///
5 "commer" 6 "media" 7 "finan" ///
8 "estate" 9 "prof" 10 "resear" 11 "pub,hea,educ" 12 "others"
label values sector sector
tab sector

*********************************************************************************************************
// for each employee, just one job in that month                                                        *
// before proceeding with the selection, keep some helpful information at the employer-employee level   *
*********************************************************************************************************
************************************************************
// type of job                                             *
// permanent contracts (open-end contract)                 *
// definition: those contract whose end date is missing    *
************************************************************
g perm_job=(end_date==.)
tab perm_job
label var perm_job "permanent job contract"
label def perm_job 1 "yes" 0 "no" 
label values perm_job perm_job
*************************************************************************
// apprenticeship: including those related to job mobility programme    *
*************************************************************************
g apprent=(tcon==4)|(tcon==5)|(tcon==6)|(tcon==7)|(tcon==45)|(tcon==46)|(tcon==47)|(tcon==48)|(tcon==49)|(tcon==50)|(tcon==51)
tab apprent
label var apprent "apprenticeship job contract: including mobility program"
label def apprent 1 "yes" 0 "no" 
label values apprent apprent
******************************************************************************
// apprenticeship: excluding those related to to job mobility programme      *
******************************************************************************
g apprenticeship=(tcon==4)|(tcon==5)|(tcon==6)|(tcon==7)|(tcon==45)|(tcon==46)|(tcon==47)|(tcon==51)
tab apprenticeship
label var apprenticeship "apprenticeship job contract: excluding mobility program"
label def apprenticeship 1 "yes" 0 "no" 
label values apprenticeship apprenticeship
*******************************************************
// full-time labour contract
*******************************************************
g full_time=(tot==1) if tot!=9
tab full_time
label var full_time "full time labour contract"
label def full_time 1 "yes" 0 "no" 
label values full_time full_time


***********************************************************
// education                                              *
***********************************************************
replace educ=20 if (tcon==7)|(tcon==48)|(tcon==5) & educ==0
replace educ=40 if (tcon==47)|(tcon==50) & educ==0

sort wid year month
tempvar educat
by wid: egen `educat'=max(educ)
replace educ=`educat' if educ==0 
list year start_date end_date educ `educat'  if wid == 993935
list year start_date end_date educ `educat'  if wid == 1014722 

g mis_edu=(educ==0) 
tab mis_edu
label var mis_edu "flag missing education"
label def mis_edu 1 "yes" 0 "no" 
label values mis_edu mis_edu

***********************************************************
// education level                                        *
***********************************************************
label var educ "education"
label def educ 0 "missing" 10 "primary school" 20 "lower secondary school" 30 "upper secondary school (voc)" 40 "upper secondary (educ)" 50 "tertiary educ: diploma(no univ)" ///
60 "tertiary educ: university diploma" 70 "laurea" 71 "laurea (3 years degree)" 72 "laurea (4 or more years degree)" 73 "laurea specialistica (ciclo unico)" 74 "laurea specialistica (2 years degree)" ///
80 "post-graduate degree" 81 "master (first level)" 82 "post-graduate diploma of specialization" 90 "PhD"
label values educ educ 


***************************************************************************************************************************
// type of benefits associated with the job 
******************************************************************************************************************************

g atob=1 if tob==13 | tob==22 | tob==23  | tob>=31 &tob<=33|tob==39|tob==40 | tob== 67 | tob == 77 | tob == 79 | tob == 86 | tob == 115 | tob == 118  
replace atob=2 if tob==15  | tob == 43 | tob==68 | tob== 69 | tob>=73 &tob<=76 |tob == 116 | tob == 119 
replace atob=3 if tob<=12| tob==17 | tob==19 | tob==20 | tob==24 | tob==25 | tob>=27&tob<=29 | tob>=34&tob<=38 | tob==41 | tob==42 | tob==44 | ///
tob >= 50& tob<= 56 | tob>=58& tob<=66 | tob==71 | tob==72 | tob==78 | tob>=80& tob<=82 | tob==87 | tob== 88 ///
| tob == 95 | tob == 96 | tob ==100 | tob ==101 | tob>=105 & tob<=114 | tob>=142 & tob<=143 
replace atob=4 if tob>=46&tob<=49 | tob == 57 | tob== 70| tob>=89 & tob<=94 | tob>=97 & tob <=99 | tob >=102 & tob <=104 | tob>=120 & tob<=122 
replace atob=5 if tob==45 | tob>=63&tob<=65 | tob>=123 & tob <= 141 | tob >=145 & tob<=160
replace atob=0 if tob==999

label var atob "Type of benefits"
label def atob 0 "no benefit" 1 "hiring inc.: perm" 2 "hiring inc.: temp" 3 "social security contr." 4 "appr or train" 5 "inc/ben to social insured"  
label values atob atob  

tab atob
***************************************************************************************************************************
// type of job 
******************************************************************************************************************************
g toj_cont=(perm_job) 
replace toj_cont=1 if end_date==.
replace toj_cont=2 if (tcon==2 | tcon==3|tcon==11 |tcon == 18 |tcon==25|tcon==27|tcon==28|tcon==30| tcon == 33 | tcon==53 |tcon==55| tcon == 57 ) & end_date!=.
replace toj_cont=3 if apprenticeship== 1 
replace toj_cont=4 if (tcon==12|tcon == 13 |tcon==20|tcon==58|tcon==59)
replace toj_cont=5 if (tcon==19)
replace toj_cont=6 if (tcon==14|tcon==15|tcon==34|tcon==35|tcon==60|tcon==61)
replace toj_cont=7 if (tcon==8|tcon==9)
replace toj_cont=8 if (tcon==31|tcon==32|tcon==37|tcon==62|tcon==63)
replace toj_cont=9 if tcon==99
label def toj_cont 0 "with enddate perm" 1 "perm" 2 "temp" 3 "appr" ///
4 "occ" 5 "paras" 6 "agency" 7 "train" 8 "self-emp" 9 "miss"
label values toj_cont toj_cont 
tab toj_cont


***********************************************************************************
//  EMPLOYER CHARACTERISTICS                                                      *
// No precise information on the employment stock (firm's size)                   *
// Precise information on employment flows:                                       *
// number of hirings                                                              * 
// number of job separations                                                      *  
// net-employment flows rates                                                     *
***********************************************************************************
sort eid year_st_date month_st_date 
tempvar flag10b
bys eid year_st_date month_st_date: gen `flag10b'=cond(eid[_n]==eid[_n-1]&wid[_n]==wid[_n-1],1,0) 
tempvar flag11a
bys eid year_st_date month_st_date: egen `flag11a'=count(wid) if `flag10b'==0

bys eid wid start_date: egen njob_access=max(`flag11a') 
replace njob_access=0 if njob_access==.
label var njob_access "Number of hirings"
label values njob_access njob_access

tempvar flag12
bys eid month year: g `flag12'=cond(year==year_st_date&month>=month_st_date&month<=month_end_date&year==year_end_date,1,0)
tempvar flag12a
bys eid month year: g `flag12a'=cond(year>year_st_date&month<=month_end_date&year==year_end_date,1,0)
tempvar flag12b
bys eid month year: g `flag12b'=cond((year>year_st_date&year<year_end_date)|(year>year_st_date&year_end_date==.),1,0)
tempvar flag12c
bys eid month year: g `flag12c'=cond(year==year_st_date&month>=month_st_date&year<year_end_date,1,0)
tempvar flag12f
bys eid month year: g `flag12f'=cond(year==year_st_date&month>=month_st_date&year_end_date==.,1,0)
tempvar flag12d
bys eid month year: g `flag12d'=cond((`flag12'==1 | `flag12a'==1|`flag12b'==1|`flag12c'==1|`flag12f'==1),1,0)

g occup=(`flag12d'==1)

// flag for identifying those who are part-time and count half of the time
tempvar flag12h
bys eid month year: gen `flag12h'=cond((tcon==16|tcon==54|tcon==55),1,0)
replace `flag12h'=1 if full_time==0

// flag for identifying those contract types that do not have to be considered for determining the firm size
tempvar flag12g
bys eid month year: gen `flag12g'=cond((tcon==4|tcon==5|tcon==6|tcon==7|tcon==8|tcon==9|tcon==14|tcon==15|tcon==19|tcon==37|tcon==45|tcon==46|tcon==47|tcon==48|tcon==49|tcon==50|tcon==51),1,0)
replace `flag12g'=1 if (tcon==12|tcon==13|tcon==20|tcon==33|tcon==58|tcon==59|tcon==34|tcon==35|tcon==60|tcon==61)
replace `flag12g'=1 if `flag12g'==0&(toj_cont==0|toj_cont==3|toj_cont==4|toj_cont==5)

// flag for identifying those who have a temporary contract that lasts less than a year
tempvar flag12o
bys eid month year: gen `flag12o'=cond(year==year_st_date&year==year_end_date&occup==1,1,0)
tempvar flag12p
bys eid wid year: egen `flag12p'=count(occup) if `flag12o'==1
tab `flag12p'

tempvar flag12e
bys eid month year: egen `flag12e'=count(wid) if occup==1&`flag12h'==0&`flag12o'==0
replace `flag12e'=0 if `flag12e'==.
tempvar flag12i
bys eid month year: egen `flag12i'=count(wid) if occup==1&`flag12h'==1&`flag12o'==0
replace `flag12i'=0 if `flag12i'==.
tempvar flag12q
bys eid month year: egen `flag12q'=count(wid) if occup==1&`flag12o'==1
replace `flag12q'=0 if `flag12q'==.

tempvar flag12l
bys eid month year: gen `flag12l'=`flag12e'+(`flag12i'/2)+(`flag12q'*(`flag12p'/12))
bys eid month year: egen over_stock_firm=max(`flag12l') if occup==1
replace over_stock_firm=0 if over_stock_firm==.
label var over_stock_firm "The monthly (int.+extern contracts) stock of employment"
label values over_stock_firm over_stock_firm


tempvar flag12m
bys eid month year: egen `flag12m'=count(wid) if occup==1&`flag12h'==0&`flag12g'==0
replace `flag12m'=0 if `flag12m'==.
tempvar flag12n
bys eid month year: gen `flag12n'=`flag12m'+(`flag12i'/2)+(`flag12q'*(`flag12p'/12))
bys eid month year: egen stock_firm=max(`flag12n') if occup==1
replace stock_firm=0 if stock_firm==.
label var stock_firm "The monthly stock of employment"
label values stock_firm stock_firm


// firm size exploiting law 68/1999
tempvar flag45a
g `flag45a'=(tob==58|tob==59)
tempvar flag45
bys eid: egen `flag45'=max(`flag45a') 
replace `flag45a'=`flag45' 
tempvar flag46
bys eid month: egen `flag46'=max(stock_firm)
sum  `flag46', d
replace `flag45a'=1 if `flag46'>=15
bys eid month: egen firm_size_a15=max(`flag45a')

tab firm_size_a15
label var firm_size_a15 "Dummy for firm's size above 15 employees"
label values firm_size_a15 firm_size_a15


sum stock_firm if (tob==90|tob==91|tob==93|tob==94|tob==98|tob==99|tob==103|tob==104|tob==121|tob==122)&month==month_st_date&year==year_st_date, d
*****************************************************************
// focusing on the 15-40 age range                              *
*****************************************************************
drop if age<15
drop if age>40



*****************************************************************************************************************
// count the number of jobs in that month\year                                                                  *
*****************************************************************************************************************
bys wid year month: egen tot_mon_jobs=count(start_date)  if occup==1
label var tot_mon_jobs "total number of jobs in a month"

bys age year month: egen tot_smon_jobs=count(start_date)  if occup==1
label var tot_smon_jobs "age total number of jobs in a month"

tempvar flag12gbis
bys wid month year: gen `flag12gbis'=cond((tcon==4|tcon==5|tcon==6|tcon==7|tcon==8|tcon==9|tcon==14|tcon==15|tcon==19|tcon==37|tcon==45|tcon==46|tcon==47|tcon==48|tcon==49|tcon==50|tcon==51),1,0)
replace `flag12gbis'=1 if (tcon==12|tcon==13|tcon==20|tcon==33|tcon==58|tcon==59|tcon==34|tcon==35|tcon==60|tcon==61)
replace `flag12gbis'=1 if `flag12g'==0&(toj_cont==0|toj_cont==3|toj_cont==4|toj_cont==5)

*****************************************************************************************************************
// count the number of external labour contracts in that month\year for each age                                *
*****************************************************************************************************************
bys age year month: egen tot_extc_jobs=count(start_date)  if occup==1&`flag12gbis'==1
label var tot_extc_jobs "age total number of external labour cont. in a month"

tempvar flag12obis
bys wid month year: gen `flag12obis'=cond(year==year_st_date&year==year_end_date&occup==1,1,0)

***********************************************************************************************************************************************
// count the number of temporary labour contracts that lasts less than a year in that given month\year for each age                           *
***********************************************************************************************************************************************
bys age year month: egen tot_temp_jobs=count(start_date)  if occup==1&`flag12obis'==1
label var tot_temp_jobs "sectorial-age total number of temporary labour cont. in a month"


tempvar flag13
bys age month year: egen `flag13'=count(wid) if (year==year_st_date)& month==month_st_date
bys age  month year: egen month_flow_emp=max(`flag13') if `flag13'>0
replace month_flow_emp=. if `flag13'==.
replace month_flow_emp=0 if month_flow_emp==.
label var month_flow_emp "age monthly flow of employment"
label values month_flow_emp month_flow_emp

//monthly flow of different types of jobs for each age
loc x `"  `"perm"' `"temp"' `"occ"'  `"par"'  "'
di  `"`x'"'
foreach n of local x {
if `"`n'"'==`"perm"' {
tempvar flag13_`n'
bys age month year: egen `flag13_`n''=count(wid) if (year==year_st_date)& month==month_st_date &(toj_cont==1|toj_cont==0)
}
else if `"`n'"'==`"temp"' {
tempvar flag13_`n'
bys age month year: egen `flag13_`n''=count(wid) if (year==year_st_date)& month==month_st_date &toj_cont==2
}
else if `"`n'"'==`"occ"' {
tempvar flag13_`n'
bys age month year: egen `flag13_`n''=count(wid) if (year==year_st_date)& month==month_st_date &toj_cont==4
}
else if `"`n'"'==`"par"' {
tempvar flag13_`n'
bys age month year: egen `flag13_`n''=count(wid) if (year==year_st_date)& month==month_st_date &toj_cont==5
}
bys age month year: egen month_flow_emp_`n'=max(`flag13_`n'') if `flag13_`n''!=0
replace month_flow_emp_`n'=. if `flag13_`n''==.
replace month_flow_emp_`n'=0 if month_flow_emp_`n'==.
}



/// labels
label var month_flow_emp_perm "age monthly flow of permanent employment"
label values month_flow_emp_perm month_flow_emp_perm
label var month_flow_emp_temp "age monthly flow of temporary job contract"
label values month_flow_emp_temp month_flow_emp_temp
label var month_flow_emp_occ "age monthly flow of occasional job contract"
label values month_flow_emp_occ month_flow_emp_occ
label var month_flow_emp_par "age monthly flow of parasubordinati job contract"
label values month_flow_emp_par month_flow_emp_par

//monthly separations for each age 
tempvar flag16
bys age month year: egen `flag16'=count(wid) if (year==year_end_date)& month==month_end_date
bys age month year: egen month_flow_sep_emp=max(`flag16') if `flag16'>0 & month>=month_end_date
replace month_flow_sep_emp=0 if `flag16'==.
label var month_flow_sep_emp "age monthly flow of employment separations"
label values month_flow_sep_emp month_flow_sep_emp

loc m `"  `"perm"' `"temp"' `"occ"'  `"par"'  "'
di  `"`m'"'
foreach j of local m {
if `"`j'"'==`"perm"'  {
tempvar flag14_`j'
bys age month year: egen `flag14_`j''=count(wid) if (year==year_end_date)& month==month_end_date & (toj_cont==1|toj_cont==0)
}
else if `"`j'"'==`"temp"' {
tempvar flag14_`j'
bys age month year: egen `flag14_`j''=count(wid) if (year==year_end_date)& month==month_end_date  &toj_cont==2
}
else if `"`j'"'==`"occ"' {
tempvar flag14_`j'
bys age month year: egen `flag14_`j''=count(wid) if (year==year_end_date)& month==month_end_date  &toj_cont==4
}
else if `"`j'"'==`"par"' {
tempvar flag14_`j'
bys age month year: egen `flag14_`j''=count(wid) if (year==year_end_date)& month==month_end_date  &toj_cont==5
}
bys age month year: egen month_flow_sep_emp_`j'=max(`flag14_`j'') if `flag14_`j''>0 & month>=month_end_date
replace month_flow_sep_emp_`j'=. if `flag14_`j''==.
replace month_flow_sep_emp_`j'=0 if month_flow_sep_emp_`j'==.
}



label var month_flow_sep_emp_perm "age monthly flow of permanent employment separations"
label values month_flow_sep_emp_perm month_flow_sep_emp_perm
label var month_flow_sep_emp_temp "age monthly flow of temporary job sep."
label values month_flow_sep_emp_temp month_flow_sep_emp_temp
label var month_flow_sep_emp_occ "age monthly flow of occasional job sep."
label values month_flow_sep_emp_occ month_flow_sep_emp_occ
label var month_flow_sep_emp_par "age monthly flow of parasubordinati job sep."
label values month_flow_sep_emp_par month_flow_sep_emp_par

bys age  month year: gen month_netflows=month_flow_emp-month_flow_sep_emp
label var month_netflows "age monthly net job flows"
label values month_netflows month_netflows

//monthly net job flows for each age 
local type "perm temp occ par"
foreach l of local type {
bys age month year: g netjobflow_`l'=month_flow_emp_`l'-month_flow_sep_emp_`l'
}
// labels
label var netjobflow_perm "age monthly net job flow rate in permanent job"
label values netjobflow_perm netjobflow_perm
label var netjobflow_temp "Monthly net job flow rate in temporary jobs"
label values netjobflow_temp netjobflow_temp
label var netjobflow_occ "Monthly net job flow rate in occasional jobs"
label values netjobflow_occ netjobflow_occ
label var netjobflow_par "Monthly net job flow rate in external jobs"
label values netjobflow_par netjobflow_par

// number of job contracts which received an incentive to hire  for each age
tempvar flag25
bys age month year: egen `flag25'=count(wid) if (atob==1|atob==2) & occup==1 
tempvar flag26
bys age month year: egen `flag26'=max(`flag25') if `flag25'>0  
replace `flag26'=0 if `flag26'==.
g int_hir_perm=`flag26'
label var int_hir_perm "N. job contracts hiring incentives"
label values int_hir_perm int_hir_perm


// number of job contracts which received a benefit that lowered the labour costs  
tempvar flag29
bys age month year: egen `flag29'=count(wid) if atob==3 & occup==1 
tempvar flag30
bys age month year: egen `flag30'=max(`flag29') if `flag29'>0  
replace `flag30'=0 if `flag29'==.
g ben_low_lab_costs=`flag30'
label var ben_low_lab_costs "N. job contracts benefitting lower labour costs"
label values ben_low_lab_costs ben_low_lab_costs

tempvar flag31
bys age month year: egen `flag31'=count(wid) if atob==4 & occup==1 
tempvar flag32
bys age month year: egen `flag32'=max(`flag31') if `flag31'>0  
replace `flag32'=0 if `flag31'==.
g int_hir_appr=`flag32'
label var int_hir_appr "N. job contracts (apprenticeship, training) hiring incentives"
label values int_hir_appr int_hir_appr

// number of job contracts that received a social insurance benefit
tempvar flag33
bys age month year: egen `flag33'=count(wid) if atob==5 & occup==1 
tempvar flag34
bys age month year: egen `flag34'=max(`flag33') if `flag33'>0  
replace `flag34'=0 if `flag33'==.
g ben_soc_insur=`flag34'
label var ben_soc_insur "N. job contracts benefitting lower social insurance tax"
label values ben_soc_insur ben_soc_insur

******************************************************************************
//  MAIN CHARACTERISTICS OF THOSE HIRED IN THE SAME MONTH                    *
******************************************************************************
// average educational level of those hired in that month for each age
tempvar flag35
bys age month_st_date year_st_date: egen `flag35'=mean(educ) if educ>0
tempvar flag36
bys wid start_date: egen `flag36'=max(`flag35')
tempvar flag37
bys age month year: egen `flag37'=mean(`flag36') if `flag36'>0
replace `flag36'=`flag37' if (`flag36'==.| `flag36'==0)
g aver_educ_jspell=`flag36'
label var aver_educ_jspell "Average educational level associated to a given age at the moment of hiring"
label values aver_educ_jspell aver_educ_jspell
set more off

/// average hiring earnings 
table year_st_date, c(m first_earn)

g CPI=1.087 if year_st_date==2009
replace CPI=1.070 if year_st_date==2010
replace CPI=1.042 if year_st_date==2011
replace CPI=1.011 if year_st_date==2012
replace CPI=1.000 if year_st_date==2013
replace CPI=0.998 if year_st_date==2014
replace CPI=0.999 if year_st_date==2015
replace CPI=1.000 if year_st_date==2016								

g first_rearn=first_earn/CPI
label var first_rearn "Real first earnings"
label values first_rearn first_rearn
tempvar flag41a
bys eid month year: g `flag41a'=cond(year==year_st_date&month>=month_st_date,1,0)
tempvar flag41b
bys eid month year: g `flag41b'=cond(year>year_st_date,1,0)
tempvar flag41
bys eid month_st_date year_st_date: egen `flag41'=mean(first_rearn) 
tempvar flag42
bys wid start_date: egen `flag42'=max(`flag41') if `flag41'>0 &(`flag41a'==1|`flag41b'==1)
g aver_rfearn=`flag42'
label var aver_rfearn "Average real first earnings associated with the job"
label values aver_rfearn aver_rfearn

// keep one job in each month
// in case of more than one job: keep permanent labour contract
// keep all apprenticeship contracts
// keep the job  that lasts longer

tempvar flag47
bys wid month year: egen `flag47'= count(start_date) 
tempvar flag48
bys wid month year: gen `flag48'= cond(toj_cont!=3&`flag47'>1,1,0) 
tempvar flag49
bys wid month year: gen `flag49'= cond(`flag48'==0&`flag47'>1,1,0) 
tempvar flag50
bys wid month year: egen `flag50'= max(end_date)

tempvar flag51
bys wid month year: gen `flag51'= cond(month>month_end_date&occup==0&`flag50'!=end_date,1,0)
drop if `flag51'==1
tempvar flag51a
bys wid month year: egen `flag51a'= count(start_date) 

tempvar flag52
bys wid month year: egen `flag52'= max(start_date)
tempvar flag53
bys wid month year: gen `flag53'= cond(end_date[_n]==end_date[_n-1]&occup==0&`flag52'!=start_date&`flag51a'>1&year>year_end_date,1,0)
drop if `flag53'==1


tempvar flag53a
bys wid month year: gen `flag53a'= cond(month[_n]==month[_n+1]&occup==0&start_date[_n]<start_date[_n+1]&year>year_end_date&end_date[_n]==end_date[_n+1],1,0)
drop if `flag53a'==1


tempvar flag54
bys wid month year: gen `flag54'= cond(month[_n]==month[_n-1]&end_date[_n-1]==.&end_date[_n]!=.,1,0)
drop if `flag54'==1

tempvar flag55
bys wid month year: gen `flag55'= cond(month[_n]==month[_n+1]&end_date[_n+1]==.&end_date[_n]!=.,1,0)
drop if `flag55'==1

tempvar flag53b
bys wid month year: egen `flag53b'= count(start_date) 

tempvar flag56
bys wid month year: egen `flag56'= max(end_date)
tempvar flag57
bys wid month year: gen `flag57'= cond(`flag56'!=end_date&`flag53b'>1&apprenticeship!= 1&end_date!=.,1,0)

drop if `flag57'==1

tempvar flag58
bys wid month year: gen `flag58'= end_date-start_date
tempvar flag59
bys wid month year: egen `flag59'= max(`flag58')
tempvar flag60
bys wid month year: gen `flag60'= cond(`flag58'!=`flag59'&`flag53b'>1&apprenticeship!= 1&end_date!=.,1,0)

drop if `flag60'==1

tempvar flag61
bys wid month year: gen `flag61'= cond(end_date==end_date[_n-1]&start_date[_n]==start_date[_n-1]&wid[_n]==wid[_n-1]&`flag53b'>1&apprenticeship!= 1&month[_n]==month[_n-1],1,0)

drop if `flag61'==1


tempvar flag62
bys wid month year: gen `flag62'= cond(toj_con!=3&toj_con[_n-1]!=toj_con[_n]&wid[_n]==wid[_n-1]&`flag53b'>1&month[_n]==month[_n-1]&end_date!=.,1,0)
drop if `flag62'==1
tempvar flag63
bys wid month year: gen `flag63'= cond(toj_con!=3&toj_con[_n+1]!=toj_con[_n]&wid[_n]==wid[_n+1]&`flag53b'>1&month[_n]==month[_n+1]&end_date!=.,1,0)
drop if `flag63'==1

tempvar flag64
bys wid month year: egen `flag64'=max(eid)
tempvar flag64a
bys wid month year: egen `flag64a'=max(first_rearn) 

 
tempvar flag65
bys wid month year: gen `flag65'= cond(`flag64a'!=first_rearn&start_date[_n-1]==start_date[_n]&end_date[_n-1]==end_date[_n]&toj_cont[_n]==toj_cont[_n-1]&wid[_n]==wid[_n-1]&`flag53b'>1&month[_n]==month[_n-1],1,0)
drop if `flag65'==1


tempvar flag65a
bys wid month year: gen `flag65a'= cond(eid!=`flag64'&`flag64a'==first_rearn&start_date[_n-1]==start_date[_n]&end_date[_n-1]==end_date[_n]&toj_cont[_n]==toj_cont[_n-1]&wid[_n]==wid[_n-1]&`flag53b'>1&month[_n]==month[_n-1],1,0)
drop if `flag65a'==1

tempvar flag65b
bys wid month year: gen `flag65b'= cond(`flag64a'!=first_rearn&start_date[_n+1]==start_date[_n]&end_date[_n+1]==end_date[_n]&toj_cont[_n]==toj_cont[_n+1]&wid[_n]==wid[_n+1]&`flag53b'>1&month[_n]==month[_n+1],1,0)
drop if `flag65b'==1

tempvar flag65c
bys wid month year: gen `flag65c'= cond(eid!=`flag64'&`flag64a'==first_rearn&start_date[_n+1]==start_date[_n]&end_date[_n+1]==end_date[_n]&toj_cont[_n]==toj_cont[_n+1]&wid[_n]==wid[_n+1]&`flag53b'>1&month[_n]==month[_n+1],1,0)
drop if `flag65c'==1


tempvar flag53b
bys wid month year: egen `flag53b'= count(start_date) 


tempvar flag66
bys wid month year: egen `flag66'= max(start_date) 
tempvar flag67
bys wid month year: gen `flag67'= cond(start_date!=`flag66'&wid[_n]==wid[_n-1]&`flag53b'>1&month[_n]==month[_n-1],1,0)
drop if `flag67'==1
tempvar flag67a
bys wid month year: gen `flag67a'= cond(start_date!=`flag66'&wid[_n]==wid[_n+1]&`flag53b'>1&month[_n]==month[_n+1],1,0)
drop if `flag67a'==1


tempvar flag68
bys wid month year: gen `flag68'= cond(start_date!=`flag66'&wid[_n]==wid[_n+1]&`flag53b'>1&month[_n]==month[_n+1],1,0)

drop if `flag68'==1


tempvar flag69
bys wid month year: gen `flag69'=(end_date==.)
tempvar flag70a
bys wid month year: egen `flag70a'= max(end_date) 


tempvar flag70
bys wid month year: gen `flag70'= cond((month[_n]==month[_n-1]|month[_n]==month[_n+1])&occup==1&`flag69'==0&`flag53b'>1&end_date!=`flag70a',1,0)
drop if `flag70'==1



tempvar flag71
bys wid month year: egen `flag71'=max(first_rearn)
tempvar flag71a
bys wid month year: egen `flag71a'=min(eid)

tempvar flag72a
bys wid month year: gen `flag72a'=cond((month[_n]==month[_n-1]|month[_n]==month[_n+1])&occup==1&`flag71a'!=eid&`flag53b'>1,1,0)
drop if `flag72a'==1

tempvar flag72
bys wid month year: gen `flag72'=cond((month[_n]==month[_n-1]|month[_n]==month[_n+1])&occup==1&`flag71'!=first_rearn&`flag53b'>1,1,0)
drop if `flag72'==1


tempvar flag73
bys wid: gen `flag73'=cond(month_st_date[_n]==month_st_date[_n-1]&eid[_n]!=eid[_n-1]&occup==1&eid[_n]!=eid[_n+1]&eid[_n-1]==eid[_n+1]&`flag53b'==1,1,0)
replace eid=eid[_n-1] if `flag73'==1

***************************************************************************
// 5) OUTCOMES AT INDIVIDUAL LEVEL (EMPLOYEE)                             *
***************************************************************************

// keep jobs that are longer than 15 days 
tempvar flag74
bys wid year: g `flag74'=0 if occup==0
replace `flag74'=1 if occup==1&year>year_st_date
tempvar flag75
bys wid year: g `flag75'=cond(occup==1&eid[_n]!=eid[_n-1]&month==month_st_date&year==year_st_date,1,0) 
replace `flag74'=1 if occup==1&`flag75'==1
tempvar flag76
bys wid year: g `flag76'=cond(occup==1&eid[_n]==eid[_n-1]&month==month_st_date&year==year_st_date&occup[_n-1]==0,1,0) 
replace `flag74'=1 if occup==1&`flag76'==1
tempvar flag77
bys wid year: g `flag77'=cond(occup==1&month_st_date==1&month==month_st_date&year==year_st_date,1,0) 
replace `flag74'=1 if occup==1&`flag77'==1
// to capture transition towards another firm in the following month I assign a zero value to the month when the job spell finishes
replace `flag74'=0 if month==month_end_date&year==year_end_date
// if a job spell starts and finishes in the same month I assign the value of 1 if it lasts longer than 15 days
tempvar flag78
bys wid year: g `flag78'=end_date-start_date
tempvar flag79
bys wid year: g `flag79'=cond(`flag78'>=15&year==year_st_date&year==year_end_date&month==month_st_date&month==month_end_date,1,0)
replace `flag74'=1 if `flag79'==1
replace `flag74'=1 if occup==1&`flag74'==.
g job_spell=`flag74'
label var job_spell "job episode"
label values job_spell job_spell
g dur_job_spell=`flag78'
label var dur_job_spell "duration of the job episode"
label values dur_job_spell dur_job_spell
tempvar flag79a
bys wid year: g `flag79a'=cond(eid[_n]!=eid[_n+1]&job_spell==0&month_end_date[_n]!=month_end_date[_n+1]&job_spell[_n+1]==1&month[_n]>month_st_date[_n+1],1,0)
replace job_spell=1 if `flag79a'==1

tempvar flag80
bys wid year: g `flag80'=cond(eid[_n]!=eid[_n-1]&job_spell[_n]==job_spell[_n-1]&job_spell==1,1,0)
g ch_firm=`flag80'
label var ch_firm "flag for changing job when still working in another firm"
label values ch_firm ch_firm

tab ch_firm


tempvar flag81
bys wid year: g `flag81'=cond(eid[_n]==eid[_n-1]&job_spell[_n]==job_spell[_n-1]&job_spell==1&dur_job_spell[_n-1]!=dur_job_spell[_n],1,0)
g ch_job_same_firm=`flag81'
tab ch_job_same_firm


**************************************************************************************
// permanent jobs                                                                    *
**************************************************************************************
tempvar flag82
bys wid year: g `flag82'=0 if job_spell==0
replace `flag82'=0 if job_spell==1&perm_job==0
replace `flag82'=1 if job_spell==1&year>year_st_date&perm_job==1
tempvar flag83
bys wid year: g `flag83'=cond(job_spell==1&perm_job==1&eid[_n]!=eid[_n-1]&month==month_st_date&year==year_st_date,1,0) 
replace `flag82'=1 if job_spell==1&`flag83'==1&perm_job==1
tempvar flag84
bys wid year: g `flag84'=cond(job_spell==1&perm_job==1&eid[_n]==eid[_n-1]&month==month_st_date&year==year_st_date&occup[_n-1]==0,1,0) 
replace `flag82'=1 if job_spell==1&`flag84'==1&perm_job==1
tempvar flag85
bys wid year: g `flag85'=cond(job_spell==1&perm_job==1&month_st_date==1&month==month_st_date&year==year_st_date,1,0) 
replace `flag82'=1 if job_spell==1&`flag85'==1&perm_job==1
replace `flag82'=1 if job_spell==1&`flag82'==.&perm_job==1

g job_spell_perm=`flag82'
label var job_spell_perm "permanent labour contract"
label values job_spell_perm job_spell_perm


tempvar flag86
bys wid year: g `flag86'=cond(eid[_n]!=eid[_n-1]&job_spell_perm[_n]==job_spell_perm[_n-1]&job_spell_perm==1,1,0)
g perm_perm=`flag86'
label var perm_perm "flag for transition from permanent to permanent labour contract"
label values perm_perm perm_perm
tab perm_perm

**************************************************************************************
// apprenticeship labour contract                                                    *
**************************************************************************************
tempvar flag87
bys wid year: g `flag87'=0 if job_spell==0
replace `flag87'=0 if job_spell==1&apprenticeship==0
replace `flag87'=1 if job_spell==1&year>year_st_date&apprenticeship==1
tempvar flag88
bys wid year: g `flag88'=cond(job_spell==1&apprenticeship==1&eid[_n]!=eid[_n-1]&month==month_st_date&year==year_st_date,1,0) 
replace `flag87'=1 if job_spell==1&`flag88'==1&apprenticeship==1
tempvar flag89
bys wid year: g `flag89'=cond(job_spell==1&apprenticeship==1&eid[_n]==eid[_n-1]&month==month_st_date&year==year_st_date&occup[_n-1]==0,1,0) 
replace `flag87'=1 if job_spell==1&`flag89'==1&apprenticeship==1
tempvar flag90
bys wid year: g `flag90'=cond(job_spell==1&apprenticeship==1&month_st_date==1&month==month_st_date&year==year_st_date,1,0) 
replace `flag87'=1 if job_spell==1&`flag90'==1&apprenticeship==1
replace `flag87'=1 if job_spell==1&`flag87'==.&apprenticeship==1
replace `flag87'=0 if month==month_end_date&year==year_end_date&job_spell==0
tempvar flag91
bys wid year: g `flag91'=cond(apprenticeship==1&month==month_st_date&year==year_st_date&month==month_end_date&dur_job_spell<15,1,0) 
replace `flag87'=0 if `flag91'==1
tempvar flag92
bys wid year: g `flag92'=cond(apprenticeship==1&((tcon==48)|(tcon==49)|(tcon==50)),1,0) 
tab `flag92'
g job_spell_appr=`flag87'
label var job_spell_appr "apprenticeship labour contract"
label values job_spell_appr job_spell_appr


**************************************************************************************
// temporary labour contract                                                         *
**************************************************************************************
tempvar flag93
bys wid year: g `flag93'=0 if job_spell==0
replace `flag93'=0 if job_spell==1&job_spell_appr==1
replace `flag93'=0 if job_spell==1&job_spell_perm==1
replace `flag93'=1 if job_spell==1&year>year_st_date&job_spell_perm==0&job_spell_appr==0
tempvar flag94
bys wid year: g `flag94'=cond(job_spell==1&apprenticeship==0&perm_job==0&eid[_n]!=eid[_n-1]&month==month_st_date&year==year_st_date,1,0) 
replace `flag93'=1 if job_spell==1&`flag94'==1&job_spell_perm==0&job_spell_appr==0
tempvar flag95
bys wid year: g `flag95'=cond(job_spell==1&apprenticeship==0&perm_job==0&eid[_n]==eid[_n-1]&month==month_st_date&year==year_st_date&occup[_n-1]==0,1,0) 
replace `flag93'=1 if job_spell==1&`flag95'==1&job_spell_perm==0&job_spell_appr==0
tempvar flag96
bys wid year: g `flag96'=cond(job_spell==1&apprenticeship==0&perm_job==0&month_st_date==1&month==month_st_date&year==year_st_date,1,0) 
replace `flag93'=1 if job_spell==1&`flag96'==1&job_spell_perm==0&job_spell_appr==0
replace `flag93'=1 if job_spell==1&`flag93'==.&job_spell_perm==0&job_spell_appr==0
replace `flag93'=0 if month==month_end_date&year==year_end_date&job_spell_perm==0&job_spell_appr==0&job_spell==0
tempvar flag93b
bys wid year: g `flag93b'=cond(apprenticeship==0&perm_job==0&month==month_st_date&year==year_st_date&month==month_end_date&dur_job_spell<15,1,0) 
replace `flag93'=0 if `flag93b'==1
tempvar flag93a
bys wid start_date: egen `flag93a'=max(`flag93')
g job_spell_temp=`flag93a'
label var job_spell_temp "temporary labour contract"
label values job_spell_temp job_spell_temp


***************************************************************************************************************
// probability of separation                                                                                  *
***************************************************************************************************************

tempvar flag104
bys wid year: g `flag104'=0 if job_spell==1
tempvar flag105
bys wid year: g `flag105'=cond(job_spell==0&job_spell[_n-1]==1&month==month_end_date&year==year_end_date,1,0) 
tempvar flag105a
bys wid: egen `flag105a'=max(`flag105')
replace `flag104'=1 if job_spell==0&`flag105a'==1&month>=month_end_date&day_end_date<15
replace `flag104'=1 if job_spell==0&`flag105a'==1&month>month_end_date&day_end_date>=15
replace `flag104'=1 if dur_job_spell<=15&month==month_end_date&year==year_end_date
tempvar flag105b
bys wid year: g `flag105b'=cond(`flag104'[_n+1]!=.&`flag104'[_n-1]==0& `flag104'==.,1,0) 
replace `flag104'=0 if `flag105b'==1


tab `flag104'
sum wid `flag104'
g prob_sep=`flag104'
replace prob_sep=1 if prob_sep==0&month==month_end_date&year==year_end_date&start_date[_n]!=start_date[_n+1]&wid[_n]==wid[_n+1]
replace prob_sep=prob_sep[_n-1] if prob_sep[_n]==.&prob_sep[_n-1]!=.&wid[_n]==wid[_n-1]
replace prob_sep=1 if prob_sep==0&start_date[_n]!=start_date[_n+1]&wid[_n]==wid[_n+1]&job_spell[_n]==1&job_spell[_n+1]==1
replace prob_sep=1 if prob_sep==0&prob_sep[_n-1]==0&start_date[_n]==start_date[_n-1]&wid[_n]==wid[_n-1]&job_spell[_n]==0&month>month_end_date
replace prob_sep=1 if prob_sep==.&year>year_end_date&job_spell==0
replace prob_sep=1 if prob_sep==0&year==year_end_date&job_spell==0&month>month_end_date

label var prob_sep "Probability of separation"
label values prob_sep prob_sep

**************************************************************************
// job experience in days for each job                                   *
**************************************************************************
tempvar flag106
bys wid year: g `flag106'=0 if job_spell==0
tempvar flag106b
bys wid year: g `flag106b'=cond((month>month_st_date&year==year_st_date|year>year_st_date),1,0)
replace `flag106'=31 if (month==1|month==3|month==5|month==7|month==8|month==10|month==12)&job_spell==1&`flag106b'==1
replace `flag106'=30 if (month==4|month==6|month==9|month==11)&job_spell==1&`flag106b'==1
replace `flag106'=28 if month==2&job_spell==1&`flag106b'==1&year!=2012
replace `flag106'=29 if month==2&job_spell==1&`flag106b'==1&year==2012
tempvar flag106a
bys wid year: g `flag106a'=cond(month!=month_end_date&(month[_n]<month_end_date[_n-1]|month_end_date[_n-1]==.)&wid[_n]==wid[_n-1]&end_date[_n]!=end_date[_n-1],1,0)
replace `flag106'=31-day_st_date if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&month==month_st_date&year==year_st_date&month!=month_end_date
replace `flag106'=30-day_st_date if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&month==month_st_date&year==year_st_date&month!=month_end_date
replace `flag106'=28-day_st_date if month_st_date==2&year==year_st_date&year!=2012&month==2&month!=month_end_date
replace `flag106'=29-day_st_date if month_st_date==2&year==year_st_date&year==2012&month==2&month!=month_end_date
replace `flag106'=31 if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&month==month_st_date&year==year_st_date&`flag106a'==1
replace `flag106'=30 if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&month==month_st_date&year==year_st_date&`flag106a'==1
replace `flag106'=28 if month_st_date==2&year==year_st_date&`flag106a'==1&year!=2012&month==2
replace `flag106'=29 if month_st_date==2&year==year_st_date&`flag106a'==1&year==2012&month==2
replace `flag106'=day_end_date if month_end_date==month&year==year_end_date&`flag106b'==1
tempvar flag106c
bys wid year: g `flag106c'=cond(month==month_st_date&month==month_end_date&year==year_st_date&year==year_end_date,1,0)
replace `flag106'=dur_job_spell if `flag106c'==1
tempvar flag106d
bys wid year: g `flag106d'=cond(month_end_date[_n-1]==month_st_date[_n]&month==month_st_date&year==year_st_date&day_st_date[_n]>day_end_date[_n-1]&wid[_n]==wid[_n-1],1,0)

replace `flag106'=31-day_st_date+day_end_date[_n-1] if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&`flag106d'==1
replace `flag106'=30-day_st_date+day_end_date[_n-1] if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&`flag106d'==1
replace `flag106'=28-day_st_date+day_end_date[_n-1] if month_st_date==2&year!=2012&`flag106d'==1
replace `flag106'=29-day_st_date+day_end_date[_n-1] if month_st_date==2&year==2012&`flag106d'==1

tempvar flag106h
bys wid year: g `flag106h'=cond((month!=month_end_date|month==month_end_date&year_end_date>year)&month==month_st_date&`flag106'==.&year==year_st_date&day_st_date>1,1,0)
replace `flag106'=31-day_st_date if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&`flag106h'==1&`flag106'==.
replace `flag106'=30-day_st_date if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&`flag106h'==1&`flag106'==.
replace `flag106'=28-day_st_date if month_st_date==2&year==year_st_date&year!=2012&`flag106h'==1&`flag106'==.
replace `flag106'=29-day_st_date if month_st_date==2&year==year_st_date&year==2012&`flag106h'==1&`flag106'==.
tempvar flag106e
bys wid year: g `flag106e'=cond(`flag106'==.&month_end_date[_n-1]==month_st_date[_n]&month==month_st_date&year==year_st_date&day_st_date[_n]<=day_end_date[_n-1]&wid[_n]==wid[_n-1]&end_date[_n-1]>start_date[_n],1,0)
replace `flag106'=31 if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&`flag106e'==1&`flag106c'!=1
replace `flag106'=30 if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&`flag106e'==1&`flag106c'!=1
replace `flag106'=28 if month_st_date==2&year!=2012&`flag106e'==1&`flag106c'!=1
replace `flag106'=29 if month_st_date==2&year==2012&`flag106e'==1&`flag106c'!=1
tempvar flag106f
bys wid year: g `flag106f'=cond(`flag106'==.&month==month_st_date&year==year_st_date&`flag106c'!=1&year_end_date[_n-1]<=year,1,0)
replace `flag106'=31-day_st_date if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&`flag106f'==1
replace `flag106'=30-day_st_date if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&`flag106f'==1
replace `flag106'=28-day_st_date if month_st_date==2&year!=2012&`flag106f'==1
replace `flag106'=29-day_st_date if month_st_date==2&year==2012&`flag106f'==1
tempvar flag106g
bys wid year: g `flag106g'=cond(`flag106'==.&year_end_date[_n-1]>year&job_spell==1,1,0)
replace `flag106'=31 if (month_st_date==1|month_st_date==3|month_st_date==5|month_st_date==7|month_st_date==8|month_st_date==10|month_st_date==12)&`flag106g'==1
replace `flag106'=30 if (month_st_date==4|month_st_date==6|month_st_date==9|month_st_date==11)&`flag106g'==1
replace `flag106'=28 if month_st_date==2&year!=2012&`flag106g'==1
replace `flag106'=29 if month_st_date==2&year==2012&`flag106g'==1


sum wid `flag106'
g job_exp=`flag106'
label var job_exp "Job experience in days at the end of the month"
label values job_exp job_exp



******************************************************************************************************************************************
// duration of no-employment periods in days at the end of the month                                                                     *
******************************************************************************************************************************************
tempvar flag107
bys wid year: g  `flag107'=31-job_exp if (month==1|month==3|month==5|month==7|month==8|month==10|month==12)
replace `flag107'=30-job_exp if (month==4|month==6|month==9|month==11)
replace `flag107'=28-job_exp if month==2&year!=2012
replace `flag107'=29-job_exp if month==2&year==2012

sum wid  `flag107'
g no_emp=`flag107'
label var no_emp "No-employment periods in days at the end of the month"
label values no_emp no_emp

***************************************************************************
// 6) COVARIATES:                                                         *
***************************************************************************



*************************************************************
/// geographical area of the workplace                      *
*************************************************************


g geo_area=1 if (row==3|row==6|row==7|row==9|row==10|row==13|row==18|row==20|row==21)
replace geo_area=2 if (row==8|row==11|row==17|row==19)
replace geo_area=3 if (row==1|row==2|row==4|row==5|row==14|row==15|row==12|row==16)
replace geo_area=4 if row>21
label var geo_area "Geographical area: workplace"
label def geo_area 1 "North" 2 "Centre" 3 "South" 4 "Abroad" 
label values geo_area geo_area

tab geo_area



*************************************************************
/// the sector of activity: 5 broad categories              *
*************************************************************

g sector5=1 if sector==1
replace sector5=2 if (sector==3|sector==2)
replace sector5=3 if sector==4
replace sector5=4 if sector==5
replace sector5=5 if sector>5


label var sector5 "sector of activity 5 categories"
label def sector5 1 "agric" 2 "manuf" 3 "build" ///
4 "commer" 5 "other"
label values sector5 sector5
tab sector5
set more off

tempvar flagmis_fearn
bys wid year: g flagmis_fearn=cond(first_rearn==.&year_st_date==year,1,0)

label var flagmis_fearn "Missing data first earnings"
label def flagmis_fearn 1 "Yes" 0 "No" 
label values flagmis_fearn flagmis_fearn
tab flagmis_fearn



***************************************************************************************************************
*                                 household services                                                          *
***************************************************************************************************************
/// flag for workers hired by households

tempvar whh
g `whh'=(inps_tow==3)
replace `whh'=1 if (tcon==10|tcon==11|tcon==52|tcon==53)

tempvar flag109a
bys wid eid: egen  `flag109a'=max(`whh')
replace `whh'=1 if  `flag109a'==1 & `whh'==0



sort wid eid start_date
tempvar flag109a
g  `flag109a'=cond(`whh'[_n]!=`whh'[_n+1]&wid[_n]==wid[_n+1]&`whh'[_n]==1,1,0)
sort wid eid start_date
tempvar flag109b
g  `flag109b'=cond(`whh'[_n]!=`whh'[_n-1]&wid[_n]==wid[_n-1]&`whh'[_n]==1,1,0)
tempvar flag109
g  `flag109'=(`flag109a'==1|`flag109b'==1)
replace `flag109'=0 if `flag109'[_n]==1&`flag109'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag109'=1 if `whh'[_n]==1&`whh'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag109'=1 if `whh'[_n]==1&`whh'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag109c
bys wid eid: g  `flag109c'=sum(`flag109')
replace `flag109'=0 if `flag109'==1&`flag109c'>1
tab `flag109'
tempvar flag110
bys wid: egen  `flag110'=sum( `flag109') 
g njob_hous=`flag110'
label var njob_hous "Number of jobs in the housing sector"
label values njob_hous njob_hous
tab njob_hous

drop if `whh'==1


/// flag for working in the agricultural sector
tempvar agric
g `agric'=cond(inps_tow==2,1,0)
replace `agric'=1 if sector==1
replace `agric'=1 if tcon==28

tempvar flag111a
bys wid eid: egen  `flag111a'=max(`agric')
replace `agric'=1 if  `flag111a'==1 & `agric'==0
tab `agric'

sort wid eid start_date
tempvar flag112a
g  `flag112a'=cond(`agric'[_n]!=`agric'[_n+1]&wid[_n]==wid[_n+1]&`agric'[_n]==1,1,0)
sort wid eid start_date
tempvar flag112b
g  `flag112b'=cond(`agric'[_n]!=`agric'[_n-1]&wid[_n]==wid[_n-1]&`agric'[_n]==1,1,0)
tempvar flag112
g  `flag112'=(`flag112a'==1|`flag112b'==1)
replace `flag112'=0 if `flag112'[_n]==1&`flag112'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag112'=1 if `agric'[_n]==1&`agric'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag112'=1 if `agric'[_n]==1&`agric'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag112c
bys wid eid: g  `flag112c'=sum(`flag112')
replace `flag112'=0 if `flag112'==1&`flag112c'>1

tab `flag112'
tempvar flag113
bys wid: egen  `flag113'=sum( `flag112') 
g njob_agric=`flag113'
label var njob_agric "Number of jobs in the agricultural sector"
label values njob_agric njob_agric
tab njob_agric


/// flag for working in the public sector
tempvar pub_sec
g `pub_sec'=cond(tcon==8|tcon==29|tcon==30,1,0)

tempvar flag114a
bys wid eid: egen  `flag114a'=max(`pub_sec')
replace `pub_sec'=1 if  `flag114a'==1 & `pub_sec'==0
tab `pub_sec'

sort wid eid start_date
tempvar flag115a
g  `flag115a'=cond(`pub_sec'[_n]!=`pub_sec'[_n+1]&wid[_n]==wid[_n+1]&`pub_sec'[_n]==1,1,0)
sort wid eid start_date
tempvar flag115b
g  `flag115b'=cond(`pub_sec'[_n]!=`pub_sec'[_n-1]&wid[_n]==wid[_n-1]&`pub_sec'[_n]==1,1,0)
tempvar flag115
g  `flag115'=(`flag115a'==1|`flag115b'==1)
replace `flag115'=0 if `flag115'[_n]==1&`flag115'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag115'=1 if `pub_sec'[_n]==1&`pub_sec'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag115'=1 if `pub_sec'[_n]==1&`pub_sec'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag115c
bys wid eid: g  `flag115c'=sum(`flag115')
replace `flag115'=0 if `flag115'==1&`flag115c'>1

tab `flag115'
tempvar flag116
bys wid: egen  `flag116'=sum( `flag115') 
g njob_pub_sect=`flag116'
label var njob_pub_sect "Number of jobs in the public sector"
label values njob_pub_sect njob_pub_sect
tab njob_pub_sect



***************************************************************************************************************
*          self-employment activities                                                                         *
***************************************************************************************************************
/// flag for self-employment 
tempvar self_emp
g `self_emp'=cond((tcon==37|toj_cont==8),1,0)

tempvar flag117a
bys wid eid: egen  `flag117a'=max(`self_emp')
replace `self_emp'=1 if  `flag117a'==1 & `self_emp'==0
tab `self_emp'

sort wid eid start_date
tempvar flag118a
g  `flag118a'=cond(`self_emp'[_n]!=`self_emp'[_n+1]&wid[_n]==wid[_n+1]&`self_emp'[_n]==1,1,0)
sort wid eid start_date
tempvar flag118b
g  `flag118b'=cond(`self_emp'[_n]!=`self_emp'[_n-1]&wid[_n]==wid[_n-1]&`self_emp'[_n]==1,1,0)
tempvar flag118
g  `flag118'=(`flag118a'==1|`flag118b'==1)
replace `flag118'=0 if `flag118'[_n]==1&`flag118'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag118'=1 if `self_emp'[_n]==1&`self_emp'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag118'=1 if `self_emp'[_n]==1&`self_emp'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag118c
bys wid eid: g  `flag118c'=sum(`flag118')
replace `flag118'=0 if `flag118'==1&`flag118c'>1

tab `flag118'

tempvar flag119
bys wid: egen  `flag119'=sum( `flag118') 
g njob_self_emp=`flag119'
label var njob_self_emp "Number of self-employment activities"
label values njob_self_emp njob_self_emp
tab njob_self_emp
g self_emp=`self_emp'

// CO data are a random sample from all labour contracts registered using the application "Unificato LAV"
// all labour contracts registered by an agency through the application "Unificato SOMM" are excluded
// all individuals registered as "Gente di Mare" are excluded

***************************************************************************************************************
* dropping agency labour contracts                                                                            *
***************************************************************************************************************
/// flag for agency labour contracts
tempvar agen
g `agen'=cond(toj_cont==6,1,0)

tempvar flag120a
bys wid eid: egen  `flag120a'=max(`agen')
replace `agen'=1 if  `flag120a'==1 & `agen'==0
tab `agen'

sort wid eid start_date
tempvar flag121a
g  `flag121a'=cond(`agen'[_n]!=`agen'[_n+1]&wid[_n]==wid[_n+1]&`agen'[_n]==1,1,0)
sort wid eid start_date
tempvar flag121b
g  `flag121b'=cond(`agen'[_n]!=`agen'[_n-1]&wid[_n]==wid[_n-1]&`agen'[_n]==1,1,0)
tempvar flag121
g  `flag121'=(`flag121a'==1|`flag121b'==1)
replace `flag121'=0 if `flag121'[_n]==1&`flag121'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag121'=1 if `agen'[_n]==1&`agen'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag121'=1 if `agen'[_n]==1&`agen'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag121c
bys wid eid: g  `flag121c'=sum(`flag121')
replace `flag121'=0 if `flag121'==1&`flag121c'>1

tab `flag121'

tempvar flag122
bys wid: egen  `flag122'=sum( `flag121') 
g njob_agen=`flag122'
label var njob_agen "Number of jobs using agency labour contract"
label values njob_agen njob_agen
tab njob_agen

drop if `agen'==1


***************************************************************************************************************
* dropping labour contracts for maritime sector                                                               *
***************************************************************************************************************
/// flag for labour contracts in the maritime sector
tempvar marit
g `marit'=cond((tcon==24|tcon==25),1,0)

tempvar flag123a
bys wid eid: egen  `flag123a'=max(`marit')
replace `marit'=1 if  `flag123a'==1 & `marit'==0
tab `marit'

sort wid eid start_date
tempvar flag124a
g  `flag124a'=cond(`marit'[_n]!=`marit'[_n+1]&wid[_n]==wid[_n+1]&`marit'[_n]==1,1,0)
sort wid eid start_date
tempvar flag124b
g  `flag124b'=cond(`marit'[_n]!=`marit'[_n-1]&wid[_n]==wid[_n-1]&`marit'[_n]==1,1,0)
tempvar flag124
g  `flag124'=(`flag124a'==1|`flag124b'==1)
replace `flag124'=0 if `flag124'[_n]==1&`flag124'[_n-1]==1&eid[_n]==eid[_n-1]
replace `flag124'=1 if `marit'[_n]==1&`marit'[_n-1]==1&eid[_n]!=eid[_n-1]
replace `flag124'=1 if `marit'[_n]==1&`marit'[_n+1]==1&eid[_n]!=eid[_n+1]
tempvar flag124c
bys wid eid: g  `flag124c'=sum(`flag124')
replace `flag124'=0 if `flag124'==1&`flag124c'>1

tab `flag124'

tempvar flag125
bys wid: egen  `flag125'=sum( `flag124') 
g njob_marit=`flag124'
label var njob_marit "Number of jobs in the maritime sector"
label values njob_marit njob_marit
tab njob_marit

drop if `marit'==1

drop _*
drop codsettore tot codqualificap* tnlc tob dtcessazionee* first_earn CPI mysample_20* mysample_* 

sort wid month year
save "$data/mydata_`k'", replace

}

