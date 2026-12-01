# starting-out-on-the-right-foot-replication
## Replication package for "Starting Out on the Right Foot: Employment Effects of an On-the-Job Training Program" by Agata Maida and Daniela Sonedda (Journal of Human Resources, 2024).

## Reference

Maida, A. and Sonedda, D. (2024). "Starting Out on the Right Foot: Employment Effects of an On-the-Job Training Program." *Journal of Human Resources*, 59(3), 905–928.

- Article: [https://jhr.uwpress.org/content/59/3/905](https://jhr.uwpress.org/content/59/3/905)
- DOI: [10.3368/jhr.1119-10578R2](https://doi.org/10.3368/jhr.1119-10578R2)

## Overview

This repository contains the Stata do-files used to build the dataset and to reproduce the tables and figures reported in the main text of the article. The article was first published online ahead of print (December 2021) under the working title *"Breaking from the starting gate on the right foot: Employment effects of an investment in human capital"*, which still appears in the headers of the do-files.

The authors' original instructions are in `MaidaSonedda_JHR_replicatiocodes_readme.pdf`.

## Data Availability and Provenance

The analysis uses the **Campione Integrato delle Comunicazioni Obbligatorie (CICO)**, version `RETR_0917_TRIMII` (data from 2009 to the second quarter of 2017), merged with the two archives on self-employment activities `AUTONOMI_0917_TRIMII` and `PROF_0917_TRIMII`.

The owner of these data is Italy's **Ministry of Labour and Social Policies**. The microdata are **not included** in this repository. They are available for research purposes upon request to the Ministry: see [https://dati.lavoro.gov.it/microdati-la-ricerca](https://dati.lavoro.gov.it/microdati-la-ricerca) (at the time of the original publication, the request form was available on the ClicLavoro portal).

## Repository Structure

```
├── shell_replication_files.do                    Master file: lists and runs all do-files in order
├── Building_thedataset/                          Dataset construction
│   ├── monthly_dataset_foreachyear.do            Builds a monthly dataset for each year
│   ├── panel_yob7379.do                          Panel for birth cohorts 1973–1979
│   ├── panel_yob8084.do                          Panel for birth cohorts 1980–1984
│   ├── panel_yob8589.do                          Panel for birth cohorts 1985–1989
│   ├── final_checks.do                           Appends the panels and runs final checks
│   └── data_fordynmodel.do                       Data for the dynamic model estimates
├── Results_reported_inthepaper/                  Tables and figures in the main text
│   ├── Figures_1and2.do                          Figures 1 and 2
│   ├── Table1.do                                 Table 1
│   ├── Table2.do                                 Table 2
│   ├── Figure3.do                                Figure 3 and panel (a) of Figure 5
│   ├── Figure4.do                                Figure 4 and panel (b) of Figure 5
│   └── Table3.do                                 Table 3
└── MaidaSonedda_JHR_replicatiocodes_readme.pdf   Authors' original replication instructions
```

## Computational Requirements

- **Software:** Stata. The user-written package `estout` is required for the tables (`ssc install estout`).
- **Hardware:** the analysis is very computer-intensive and requires access to a powerful server. The original analysis was run on the Marconi supercomputer at CINECA (ISCRA Class C Project n. EWEiHC-HP10C7SDEV).

## Instructions to Replicators

1. Obtain the CICO microdata from the Ministry of Labour and Social Policies (see above).
2. Set the reference folders (`$data`, `$do`, `$log`, `$tables`, `$graphs`) at the top of `shell_replication_files.do`.
3. **Build the dataset.** `monthly_dataset_foreachyear.do` contains a loop over the relevant years; for the article, it was run separately for each year. The panel is then built separately for each group of birth cohorts (`panel_yob*.do`), and the panels are appended in `final_checks.do`.
4. **Reproduce the results.** Run the do-files in `Results_reported_inthepaper/`, in the order listed in the shell file (which follows the order of the article).

Given the computational burden, the authors advise running each file separately rather than executing the shell file in a single pass.

**Note:** `shell_replication_files.do` also calls `append_monthly_datasets.do` (appending the monthly datasets before the panels are built), which is not included in this package.

The Online Appendix is not covered by this package. Researchers interested in replicating it can contact Daniela Sonedda (daniela.sonedda@uninsubria.it).

## License

This replication package is released under the Creative Commons Attribution 4.0 International License (CC BY 4.0). See `LICENSE`.

## Citation

If you use this replication package, please cite the article above. Citation metadata are provided in `CITATION.cff`.

## DOI

This replication package is archived at Zenodo:

[10.5281/zenodo.24713731](https://doi.org/10.5281/zenodo.24713731)
