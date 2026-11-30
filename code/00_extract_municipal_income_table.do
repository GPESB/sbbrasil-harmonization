********************************************************************
* EXTRACT THE MUNICIPAL INCOME TABLE FROM THE HARMONIZED DATABASE
*
* Recreates rdpc_municipal_sbbrasil.dta (and a .csv copy), the table
* of municipal per capita household income used by
* 01_harmonization.do, from the harmonized database already built.
*
* The table contains, for each survey year and sampled municipality:
*   ano             survey year
*   cod_mun6        municipality, 6-digit IBGE code
*   rdpc_municipal  municipal per capita household income (R$, Census)
*   rdpc_rank       municipality's rank among all Brazilian
*                   municipalities in that Census (1 = lowest)
*   rdpc_percentil  percentile position (0-1) in that Census
*   rdpc_censo      reference Census (2000, 2010, or 2022)
*
* Source of the income values: Brazilian Demographic Censuses 2000,
* 2010, and 2022 (IBGE). Percentiles were computed among ALL Brazilian
* municipalities, not only those sampled in SB Brasil.
********************************************************************

clear all
set more off
version 14

* Adjust to the folder that contains the harmonized database
cd "C:\Users\fercu\Documents\Documentos\UNIP\Areas de concentração na UNIP e no SUCUPIRA\Projeto - Desigualdades em saúde bucal e avaliação de políticas públicas no Brasil\Artigo 1 - SB Brasil\Artigo 1"

use "sbbrasil_harmonizado_2003_2010_2023.dta", clear

keep ano cod_mun6 rdpc_municipal rdpc_rank rdpc_percentil rdpc_censo
drop if missing(cod_mun6) | missing(rdpc_municipal)
duplicates drop

* Check: each municipality must appear only once per year
isid ano cod_mun6

sort ano cod_mun6
label data "Municipal per capita household income (Census 2000, 2010, 2022)"

save "rdpc_municipal_sbbrasil.dta", replace
export delimited using "rdpc_municipal_sbbrasil.csv", replace

* Number of municipalities per year
tab ano
