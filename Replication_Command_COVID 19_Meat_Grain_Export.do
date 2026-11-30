
//UPLOADING DATASET For Meat: Beef+Pork+Poultry

use "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/combined_beef_pork_poultry.dta", clear

//UPLOADING DATASET For Beef
import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Beef/Export_Beef_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear

//Reload Poultry dataset after the 

import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Poultry/Export_poultry_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear

//Reload Pork dataset after the 

import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Pork/Export_Pork_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear

use "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/combined_soy_corn_wheat.dta", clear

import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Corn/Export_Corn_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear

import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Soybean/Export_Soybean_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear

import excel "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data/Wheat/Export_Wheat_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear



// preparing interest variables

replace Country = "zzz" if  Country == "Iceland"

encode Country, generate(country)
encode Year_Month, generate(year_month)
encode Product, generate(product)
encode Month, generate(month)



replace new_deathsUSA = 0 if new_deathsUSA ==.
replace new_vaccinationsUSA = 0 if new_vaccinationsUSA ==.

replace new_deathsOthers = 0 if new_deathsOthers ==.
replace new_vaccinationsOthers = 0 if new_vaccinationsOthers ==.

replace stringency_indexUSA = 0 if stringency_indexUSA==.
replace stringency_indexOthers = 0 if stringency_indexOthers==.


replace aged_65_olderUSA = 0 if aged_65_olderUSA ==.
replace aged_65_olderOthers = 0 if aged_65_olderOthers ==.

gen new_deathsUSA_wo_65olderUSA = new_deathsUSA * (1 - (aged_65_olderUSA/100))
gen new_deathsOthers_wo_65Others = new_deathsOthers* (1-(aged_65_olderOthers/100))

gen year =Year




//converting the values to asinh, so that we can consider 0 in the model

gen COVID_new_deaths_USA = asinh(new_deathsUSA)
gen COVID_new_deaths_j = asinh(new_deathsOthers)
gen COVID_new_vaccinations_USA = asinh(new_vaccinationsUSA)
gen COVID_new_vaccinations_j = asinh(new_vaccinationsOthers)
gen COVID_stringency_index_USA = asinh(stringency_indexUSA)
gen COVID_stringency_index_j = asinh(stringency_indexOthers)


gen COVID_hosp_patients_USA = asinh(hosp_patientsUSA)
gen COVID_hosp_patients_j = asinh(hosp_patientsOthers)
gen COVID_aged_65_older_USA = asinh(aged_65_olderUSA)
gen COVID_aged_65_older_j = asinh(aged_65_olderOthers)
gen COVID_gdp_per_capita_USA = asinh(gdp_per_capitaUSA)
gen COVID_gdp_per_capita_j = asinh(gdp_per_capitaOthers)
gen COVID_new_deathsUSA_wo_65USA = asinh(new_deathsUSA_wo_65olderUSA)
gen COVID_new_deathsUSA_wo_65USACF = asinh(new_deathsUSA_wo_65olderUSA*0.05)
gen COVID_new_deathsOthers_wo_65_j = asinh(new_deathsOthers_wo_65Others)
gen COVID_new_deathsOthers_wo_65_jCF = asinh(new_deathsOthers_wo_65Others*0.05)
gen COVID_new_vaccinations_USA_C2    = 0                               
gen COVID_new_vaccinations_j_C2     = 0
gen COVID_new_vaccinations_USA_CF = asinh(new_vaccinationsUSA*2)
gen COVID_new_vaccinations_j_CF = asinh(new_vaccinationsOthers*2)


//gen fixed effects
egen year_FE = group (year)
tabulate year_FE, generate (year_FE)

egen importer = group (country)
egen imp_year_FE = group (country year)
tabulate imp_year_FE, generate (imp_year_FE)

egen j_k_y = group (country product year)
egen j_k_yFE = group (country product year)  
egen j_k_m = group (country product month) 
egen j_y_m = group (country year month) 

egen k_y = group (product year)
egen k_yFE = group (product year)
egen month_FE = group(month)
egen year_month_FE = group (year month)
egen j_k = group(country product)
egen j_k_FE = group(country product)


//regression

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j COVID_gdp_per_capita_j, a(month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_stringency_index_USA COVID_stringency_index_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

summarize ExportValue



//Baseline

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y  FEh1=j_k_FE FEh2=month_FE FEh3=k_y) d

gen tij_cel_baseline = exp(_b[COVID_new_deathsUSA_wo_65USA]*COVID_new_deathsUSA_wo_65USA + _b[COVID_new_deathsOthers_wo_65_j]*(COVID_new_deathsOthers_wo_65_j*1) + _b[COVID_new_vaccinations_j]*COVID_new_vaccinations_j*1 + _b[COVID_new_vaccinations_USA]*COVID_new_vaccinations_USA +FEh1+ FEh2)

gen log_tij_cel_baseline = log(tij_cel_baseline)

ppmlhdfe ExportValue, ///
    absorb(k_y j_k_y) ///
    offset(log_tij_cel_baseline) ///
    nocons tol(1e-04) d

predict ExportValue_hatbaseline, mu


//CounterFactual: Policy 1

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y  FEh11=j_k_FE FEh21=month_FE FEh31=k_y) d

gen tij_cel_counter = exp(_b[COVID_new_deathsOthers_wo_65_j]*(COVID_new_deathsOthers_wo_65_jCF) +_b[COVID_new_deathsUSA_wo_65USA]*COVID_new_deathsUSA_wo_65USACF + _b[COVID_new_vaccinations_j]*COVID_new_vaccinations_j_CF + _b[COVID_new_vaccinations_USA]*COVID_new_vaccinations_USA_CF+ FEh11+ FEh21)


gen log_tij_cel_counter = log(tij_cel_counter)



ppmlhdfe ExportValue, ///
    absorb(k_y j_k_y) ///
    offset(log_tij_cel_counter) ///
    nocons tol(1e-04) d

predict ExportValue_hatcounter, mu

gen diff1 = ExportValue_hatcounter-ExportValue_hatbaseline

table year, statistic(sum diff1)

//Scenario 2

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y  FEh12=j_k_FE FEh22=month_FE FEh32=k_y) d


gen tij_cel_counter2 = exp(_b[COVID_new_deathsOthers_wo_65_j]*(COVID_new_deathsOthers_wo_65_j) +_b[COVID_new_deathsUSA_wo_65USA]*COVID_new_deathsUSA_wo_65USA + _b[COVID_new_vaccinations_j]*COVID_new_vaccinations_j_CF + _b[COVID_new_vaccinations_USA]*COVID_new_vaccinations_USA_CF+ FEh12+ FEh22)


gen log_tij_cel_counter2 = log(tij_cel_counter2)



ppmlhdfe ExportValue, ///
    absorb(k_y j_k_y) ///
    offset(log_tij_cel_counter2) ///
    nocons tol(1e-04) d

predict ExportValue_hatcounter2, mu

gen diff2 = ExportValue_hatcounter2-ExportValue_hatbaseline

//Scenario 3

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y FEh13=j_k_FE FEh23=month_FE FEh33=k_y) d


gen tij_cel_counter3 = exp(_b[COVID_new_deathsOthers_wo_65_j]*(COVID_new_deathsOthers_wo_65_jCF) +_b[COVID_new_deathsUSA_wo_65USA]*COVID_new_deathsUSA_wo_65USACF + _b[COVID_new_vaccinations_j]*COVID_new_vaccinations_j + _b[COVID_new_vaccinations_USA]*COVID_new_vaccinations_USA+ FEh13+ FEh23)


gen log_tij_cel_counter3 = log(tij_cel_counter3)



ppmlhdfe ExportValue, ///
    absorb(k_y j_k_y) ///
    offset(log_tij_cel_counter3) ///
    nocons tol(1e-04) d

predict ExportValue_hatcounter3, mu

gen diff3 = ExportValue_hatcounter3-ExportValue_hatbaseline

table year, statistic(sum diff1 diff2 diff3)

keep if year == 2021 | year == 2022

browse year month country product diff1 diff2 diff3


// ==========================================================
// 2. PREPARE DATA (TOP 10 GAINS - DELTA PEAK AUGUST 2021)
// ==========================================================
preserve
    // Focus on the peak month of the 2021 Delta Wave
    keep if year == 2021 & Month == "August"
    drop if missing(country)

    // Aggregate absolute dollar changes by country for this specific month
    collapse (sum) diff1 diff2 diff3, by(country)

    // Force strict ranking order by Scenario 1 Gains
    gsort -diff1
    gen rank = _n
    keep if rank <= 10

    // Create a precise numerical plotting order matching our sort sequence
    gen plotord = _n

// ==========================================================
// 3. GENERATE DYNAMIC LABELS
// ==========================================================
    capture confirm numeric variable country
    if _rc==0 {
        decode country, gen(country_name)
        local ctrylbl country_name
    }
    else {
        local ctrylbl country
    }

    // Map string country names perfectly onto our sorted plotting axis
    lab define plotlbl 0 "", replace
    forvalues i = 1/`=_N' {
        local thislab = `ctrylbl'[`i']
        lab define plotlbl `i' "`thislab'", add
    }
    lab values plotord plotlbl

// ==========================================================
// 4. FINAL RESORTED JOURNAL BAR GRAPH
// ==========================================================
    graph bar diff1 diff2 diff3, ///
        over(plotord, sort(1) descending label(angle(45) labsize(vsmall))) ///
        title("Top 10 Export Destinations by Wheat Volume Gains (August 2021)", size(medium)) ///
        ytitle("Change in Exports (Thousands of Dollars)") ///
        bargap(15) ///
        bar(1, color(navy) lcolor(black) lwidth(thin)) ///         // Scenario 1: Navy
        bar(2, color(maroon) lcolor(black) lwidth(thin)) ///       // Scenario 2: Maroon
        bar(3, color(forest_green) lcolor(black) lwidth(thin)) /// // Scenario 3: Forest Green
        legend(order(1 "Scenario 1: Ideal World" 2 "Scenario 2: Double Vaccinations" 3 "Scenario 3: 5% Mortality") ///
               position(6) rows(1) region(lcolor(none)) size(small)) ///
        graphregion(color(white)) bgcolor(white)

// ==========================================================
// 5. EXPORT THE GRAPH
// ==========================================================
    graph export "top10_export_gains_August2021.png", as(png) replace
restore


//Robustness Check

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_stringency_index_USA COVID_stringency_index_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j, a(j_k_y j_k month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j COVID_gdp_per_capita_j, a(month_FE k_y) vce(cluster country)



************************************************************
* 0) (Optional) Set a project folder so you don't repeat paths
************************************************************
cd "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data"

************************************************************
* 1) Beef
************************************************************
import excel "Beef/Export_Beef_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "beef"
save "Beef/beef_unique.dta", replace

************************************************************
* 2) Pork
************************************************************
import excel "Pork/Export_Pork_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "pork"
save "Pork/pork_unique.dta", replace

************************************************************
* 3) Poultry
************************************************************
import excel "Poultry/Export_poultry_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "poultry"
save "Poultry/poultry_unique.dta", replace

************************************************************
* 4) Append into one combined dataset
************************************************************
use "Beef/beef_unique.dta", clear
append using "Pork/pork_unique.dta"
append using "Poultry/poultry_unique.dta"

* Quick checks
tab commodity
describe
save "combined_beef_pork_poultry.dta", replace

* Set base folder (optional but recommended)
cd "/Users/dipanwitabarai/Google Drive/WSU/Research/Poultry_Trade/Final_code_Data"

************************************************
* Soybean
************************************************
import excel "Soybean/Export_Soybean_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "soybean"
save "Soybean/soybean_unique.dta", replace

************************************************
* Corn
************************************************
import excel "Corn/Export_Corn_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "corn"
save "Corn/corn_unique.dta", replace

************************************************
* Wheat
************************************************
import excel "Wheat/Export_Wheat_COVID_j_US_unique.xlsx", sheet("Sheet1") firstrow clear
gen str10 commodity = "wheat"
save "Wheat/wheat_unique.dta", replace

use "Soybean/soybean_unique.dta", clear
append using "Corn/corn_unique.dta"
append using "Wheat/wheat_unique.dta"

tab commodity
save "combined_soy_corn_wheat.dta", replace

//Robustness: S5 and S6

ppmlhdfe ExportValue COVID_new_deathsUSA_wo_65USA COVID_new_deathsOthers_wo_65_j COVID_new_vaccinations_USA COVID_new_vaccinations_j COVID_gdp_per_capita_j, a(month_FE k_y) vce(cluster country)

ppmlhdfe ExportValue COVID_stringency_index_USA COVID_stringency_index_j, a(j_k_y j_k month_FE k_y) vce(cluster country)
