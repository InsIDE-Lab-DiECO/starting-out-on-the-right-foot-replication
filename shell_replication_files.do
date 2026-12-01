************************************************************************
* Shell file to replicate results in:                                  *
*         Breaking from the starting gate on the right foot:           *
*         Employment effects of an investment in human capital         *
*              by Agata Maida and Daniela Sonedda                      *
************************************************************************


* PRELIMINARIES
clear all
macro drop _all
set more off


// Define the reference folders 
global data "../data"
global do "../do"
global log "../log"
global tables "../tables"
global graphs "../graphs"

cd "$do"


*********************************************************************************
*                              Building the dataset                             *
*********************************************************************************

* Monthly dataset in a year
do "monthly_dataset_foreachyear.do"

* Append monthly datasets
do "append_monthly_datasets.do"

* Panel data for relevant cohorts
do "panel_yob7379.do"
do "panel_yob8084.do"
do "panel_yob8589.do"

* Append panel data and final checks
do "final_checks.do"

* Data for the dynamic model estimates
do "data_fordynmodel.do"


*********************************************************************************
* These files format the output into the tables and figures shown in the paper. *
*********************************************************************************



* FIGURES 1 AND 2
do "Figures_1and2.do"

* TABLE 1
do "Table1.do"

* TABLE 2
do "Table2.do"

* FIGURE 3 and panel (a) of FIGURE 5
do "Figure3.do"

* FIGURE 4 and panel (b) of FIGURE 5
do "Figure4.do"

* TABLE 3
do "Table3.do"



