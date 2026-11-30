********************************************************************
* SB BRASIL 2003 x 2010 x 2023 — HARMONISATION
* Adolescents aged 15 to 19 years
*
* Creates, from the THREE ORIGINAL DATABASES, a single stacked database:
*     sbbrasil_harmonizado_2003_2010_2023.dta
*
* The original databases are not modified (all work is done in
* memory and saved to a new file).
*
* Methodological decisions implemented (see variable dictionary):
*  1. Population: 15-19 years (2003/2010 by age; 2023 by grupo_estudo,
*     so as not to lose 1 participant of the group with missing age).
*  2. Decayed teeth = code 1 (decayed) in the three surveys.
*     Sensitivity variable: + code 2 (restored with caries).
*  3. Income in MW with EXACT CUT-OFF (no rounding):
*     2003 MW = R$240 (same reference as the FXREFAM variable in the database);
*     2010 bands QUEST_04 (≤R$500 = ≤1 MW); 2023 MW = R$1,320.
*  4. Examination without clinical information -> outcomes missing (never zero).
*  5. Municipality: 6-digit IBGE code in the three surveys (2003: CIDADE,
*     not MUNICIPI, which repeats across states).
*  6. Design: 2003 without weights (stratum = region x size; PSU = municipality);
*     2010 BWGR_ET/DOMINIO/CLUSTER; 2023 wi_pesodel/estrato/setor.
*  7. Records identical to another record are FLAGGED
*     (dup_suspeito), not excluded.
*
* Requires: rdpc_municipal_sbbrasil.dta (municipal per capita income by year,
* extracted from previously built analysis databases).
********************************************************************

clear all
set more off
version 14

*------------------------------------------------------------------*
* 0. PATHS — ADJUST
*------------------------------------------------------------------*
global pasta "C:\CAMINHO\PARA\A\PASTA\DO\PROJETO"   // adjust

global b2003 "$pasta\SBBrasil 2003\banco sbbrasil_2003.dta"
global b2010 "$pasta\SBBrasil 2010\banco sbbrasil_2010.dta"
global b2023 "$pasta\SBBrasil 2023\banco sbbrasil_2023.dta"
global rdpc  "$pasta\Harmonizado\rdpc_municipal_sbbrasil.dta"
global saida "$pasta\Harmonizado\sbbrasil_harmonizado_2003_2010_2023.dta"

* Harmonised variables kept from each year
global manter id_original identifi_2003 dup_suspeito ano idade sexo ///
    racacor racacor_orig regiao uf cod_mun6 capital ///
    renda_reais sal_min renda_sm renda_faixa_2010 ///
    exame_valido dentes_cariados dentes_rest_carie ///
    nt_2superf nt_pulpar nt_extracao ///
    peso estrato_orig upa_orig desenho_completo

tempfile h2003 h2010 h2023


********************************************************************
* 1. SB BRASIL 2003
********************************************************************
use "$b2003", clear

gen long linha_original = _n

* Identical records (all variables except IDENTIFI)
quietly ds identifi linha_original, not
local todas `r(varlist)'
bysort `todas' (linha_original): gen byte dup_suspeito = (_n > 1)
sort linha_original

keep if idade >= 15 & idade <= 19

gen int ano = 2003
gen id_original = strtrim(string(linha_original, "%12.0f"))
gen double identifi_2003 = identifi

* Sex: 1 male / 2 female  ->  0 male / 1 female
gen byte sexo_h = .
replace sexo_h = 0 if sexo == 1
replace sexo_h = 1 if sexo == 2
drop sexo
rename sexo_h sexo

* Race/skin colour (GRP_ETNI string): B white; N preto; P pardo; A Asian;
* I Indigenous; 9 no information
gen racacor_orig = grp_etni
gen byte racacor = .
replace racacor = 1 if grp_etni == "B"
replace racacor = 2 if inlist(grp_etni, "N", "P")
replace racacor = 3 if grp_etni == "A"
replace racacor = 4 if grp_etni == "I"

gen byte regiao_h = regiao
drop regiao
rename regiao_h regiao
gen byte uf = estado
gen long cod_mun6 = cidade

gen byte capital = .
replace capital = 1 if cap_int == 1
replace capital = 0 if cap_int == 2

* Income: RENDAFAM in R$ (99999 = no information)
gen double renda_reais = rendafam if rendafam != 99999
gen double sal_min = 240
gen double renda_sm = renda_reais / 240
gen byte renda_faixa_2010 = .

* Valid examination: no assessable permanent tooth (all 8/9)
gen byte exame_valido = 1
replace exame_valido = 0 if totperma == 0 & t_cpo == 0

gen dentes_cariados   = t_cariad if exame_valido == 1
gen dentes_rest_carie = t_rescar if exame_valido == 1
gen nt_2superf        = trata_2  if exame_valido == 1
gen nt_pulpar         = trata_5  if exame_valido == 1
gen nt_extracao       = trata_6  if exame_valido == 1

* Design: no weights; stratum = region x size (25 strata, 10 municipalities each);
* PSU = municipality
gen double peso = .
gen estrato_orig = regiao * 10 + portemun
gen upa_orig = strtrim(string(cidade, "%12.0f"))
gen byte desenho_completo = 0

keep $manter
save `h2003'


********************************************************************
* 2. SB BRASIL 2010
********************************************************************
use "$b2010", clear

gen long linha_original = _n

quietly ds linha_original, not
local todas `r(varlist)'
bysort `todas' (linha_original): gen byte dup_suspeito = (_n > 1)
sort linha_original

keep if idade >= 15 & idade <= 19

gen int ano = 2010
gen id_original = strtrim(string(linha_original, "%12.0f"))
gen double identifi_2003 = .

gen byte sexo_h = .
replace sexo_h = 0 if sexo == 1
replace sexo_h = 1 if sexo == 2
drop sexo
rename sexo_h sexo

* GRP_ETNI: 1 white; 2 preto; 3 Asian; 4 pardo; 5 Indigenous
gen racacor_orig = strtrim(string(grp_etni))
gen byte racacor = .
replace racacor = 1 if grp_etni == 1
replace racacor = 2 if inlist(grp_etni, 2, 4)
replace racacor = 3 if grp_etni == 3
replace racacor = 4 if grp_etni == 5

gen byte regiao_h = regiao
drop regiao
rename regiao_h regiao
gen byte uf = estado
gen long cod_mun6 = floor(cod_mun / 10)

gen byte capital = .
replace capital = 1 if cap_int == 1
replace capital = 0 if cap_int == 2

* Income: bands only (QUEST_04); continuous income does not exist
gen double renda_reais = .
gen double sal_min = 510
gen double renda_sm = .
gen byte renda_faixa_2010 = quest_04

* Examination: EXAME == 1 performed; 2-5 not performed
gen byte exame_valido = (exame == 1)

gen dentes_cariados   = p_cariado if exame_valido == 1
gen dentes_rest_carie = p_rescar  if exame_valido == 1
gen nt_2superf        = nt_2      if exame_valido == 1
gen nt_pulpar         = nt_5      if exame_valido == 1
gen nt_extracao       = nt_6      if exame_valido == 1

* Design: BWGR_ET is a string with decimal comma. Do not use CLUSTER2.
destring bwgr_et, gen(peso) dpcomma
gen estrato_orig = dominio
gen upa_orig = strtrim(string(cluster, "%20.0f"))
gen byte desenho_completo = 1

keep $manter
save `h2010'


********************************************************************
* 3. SB BRASIL 2023
********************************************************************
use "$b2023", clear

quietly ds codigo, not
local todas `r(varlist)'
gen long linha_original = _n
bysort `todas' (linha_original): gen byte dup_suspeito = (_n > 1)
sort linha_original

keep if grupo_estudo == "15_19_anos"

drop ano
gen int ano = 2023
gen id_original = strtrim(string(codigo, "%12.0f"))
gen double identifi_2003 = .

gen byte sexo_h = .
replace sexo_h = 0 if sexo == 1
replace sexo_h = 1 if sexo == 2
drop sexo
rename sexo_h sexo

* COR_RACA: 1 white; 2 preto; 3 Asian; 4 pardo; 5 Indigenous; 9 no information
gen racacor_orig = strtrim(string(cor_raca))
gen byte racacor = .
replace racacor = 1 if cor_raca == 1
replace racacor = 2 if inlist(cor_raca, 2, 4)
replace racacor = 3 if cor_raca == 3
replace racacor = 4 if cor_raca == 5

gen byte regiao_h = regiao
drop regiao
rename regiao_h regiao
gen byte uf = cod_uf
* Municipality: first 6 digits of the census tract
gen long cod_mun6 = real(substr(setor, 1, 6))

drop capital    // original 0/1 variable; recreated from CAPINT
gen byte capital = .
replace capital = 1 if capint == 1
replace capital = 0 if capint == 2

* Income: RENDAFAMILIAR in R$; MW = R$1,320 (the same used in the SM variable)
gen double renda_reais = rendafamiliar
gen double sal_min = 1320
gen double renda_sm = renda_reais / 1320
gen byte renda_faixa_2010 = .

gen byte exame_valido = !missing(cariado)

gen dentes_cariados   = cariado
gen dentes_rest_carie = restaurado_com_carie
gen nt_2superf        = nt_rest_2superf
gen nt_pulpar         = nt_tratpulpar
* nt_extracao already exists with this name in the 2023 database

gen double peso = wi_pesodel
gen estrato_orig = estrato
gen upa_orig = setor
gen byte desenho_completo = 1

* Auxiliary variables to compare adolescents with and without income data (Appendix Table 5)
* (9 / 88 = no information -> missing)
local aux pessoas_dom dormitorio_dom televisao geladeira aparelhosom ///
    microondas telfixo telcelular maqlavarroupa maqlavarlouca ///
    computador carros internet bpc bolsafamilia outrosprogsociais ///
    agua escolaridade anosestudo
local auxvars
foreach v of local aux {
    gen aux23_`v' = `v'
    local auxvars `auxvars' aux23_`v'
}
foreach v in televisao geladeira aparelhosom microondas telfixo ///
    telcelular maqlavarroupa maqlavarlouca computador carros internet ///
    bpc bolsafamilia outrosprogsociais agua escolaridade {
    replace aux23_`v' = . if aux23_`v' == 9
}
replace aux23_anosestudo = . if aux23_anosestudo == 88

keep $manter `auxvars'
save `h2023'


********************************************************************
* 4. STACK
********************************************************************
use `h2003', clear
append using `h2010'
append using `h2023'

gen str20 id_harm = string(ano) + "_" + id_original
isid id_harm

*------------------------------------------------------------------*
* 4.1 Income in MW — exact cut-off
*------------------------------------------------------------------*
gen byte renda_sm_cat = .
replace renda_sm_cat = 1 if !missing(renda_sm) & renda_sm <= 1
replace renda_sm_cat = 2 if !missing(renda_sm) & renda_sm > 1 & renda_sm <= 3
replace renda_sm_cat = 3 if !missing(renda_sm) & renda_sm > 3 & renda_sm <= 5
replace renda_sm_cat = 4 if !missing(renda_sm) & renda_sm > 5

* 2010: approximate harmonisation of bands (boundaries: R$501-510,
* R$1,501-1,530 and R$2,501-2,550 not identifiable)
replace renda_sm_cat = 1 if ano == 2010 & inlist(renda_faixa_2010, 1, 2)
replace renda_sm_cat = 2 if ano == 2010 & renda_faixa_2010 == 3
replace renda_sm_cat = 3 if ano == 2010 & renda_faixa_2010 == 4
replace renda_sm_cat = 4 if ano == 2010 & inlist(renda_faixa_2010, 5, 6, 7)

gen byte baixa_renda = .
replace baixa_renda = 1 if renda_sm_cat == 1
replace baixa_renda = 0 if inlist(renda_sm_cat, 2, 3, 4)

gen byte renda_faltante = missing(renda_sm_cat)

*------------------------------------------------------------------*
* 4.2 Outcomes
*------------------------------------------------------------------*
gen dentes_cariados_total = dentes_cariados + dentes_rest_carie

gen byte necessidade_complexa = .
replace necessidade_complexa = 1 if ///
    (nt_2superf  > 0 & !missing(nt_2superf)) | ///
    (nt_pulpar   > 0 & !missing(nt_pulpar))  | ///
    (nt_extracao > 0 & !missing(nt_extracao))
replace necessidade_complexa = 0 if ///
    nt_2superf == 0 & nt_pulpar == 0 & nt_extracao == 0

*------------------------------------------------------------------*
* 4.3 Vulnerabilities, Jeopardy and intersectional groups
*------------------------------------------------------------------*
gen byte vuln_sexo = sexo
gen byte vuln_raca = .
replace vuln_raca = 0 if racacor == 1
replace vuln_raca = 1 if racacor == 2
gen byte vuln_renda = baixa_renda

* Missing in any component -> missing (automatic propagation)
gen byte jeopardy = vuln_sexo + vuln_raca + vuln_renda
gen byte grupo_interseccional = 1 + 4*vuln_sexo + 2*vuln_raca + vuln_renda

*------------------------------------------------------------------*
* 4.4 Municipality x year and contextual indicator
*------------------------------------------------------------------*
gen double mun_ano = ano * 1000000 + cod_mun6
format mun_ano %12.0f

merge m:1 ano cod_mun6 using "$rdpc", keep(master match)
assert _merge == 3
drop _merge

*------------------------------------------------------------------*
* 4.5 Sampling design with identifiers unique across years
*------------------------------------------------------------------*
gen estrato = ano * 100 + estrato_orig
egen upa = group(ano upa_orig)

*------------------------------------------------------------------*
* 4.6 Analytical samples (complete cases)
*------------------------------------------------------------------*
gen byte amostra_intersec = !missing(grupo_interseccional, dentes_cariados)
gen byte amostra_modelo   = amostra_intersec == 1 & ///
    !missing(idade, rdpc_percentil)


********************************************************************
* 5. LABELS
********************************************************************
label define simnao   0 "No" 1 "Yes", replace
label define sexo_l   0 "Male" 1 "Female", replace
label define raca_l   1 "White" 2 "Black (preto+pardo)" 3 "Asian" 4 "Indigenous", replace
label define reg_l    1 "North" 2 "Northeast" 3 "Southeast" 4 "South" 5 "Central-West", replace
label define cap_l    0 "Non-capital" 1 "Capital", replace
label define f2010_l  1 "Up to R$250" 2 "R$251-500" 3 "R$501-1,500" 4 "R$1,501-2,500" ///
                      5 "R$2,501-4,500" 6 "R$4,501-9,500" 7 "> R$9,500", replace
label define rcat_l   1 "<=1 MW" 2 ">1-3 MW" 3 ">3-5 MW" 4 ">5 MW", replace
label define baixa_l  0 ">1 MW" 1 "<=1 MW", replace
label define vraca_l  0 "White" 1 "Black", replace
label define jeop_l   0 "0 vulnerabilities" 1 "1 vulnerability" ///
                      2 "2 vulnerabilities" 3 "3 vulnerabilities", replace
label define grupo_l  1 "White male >1 MW"  2 "White male <=1 MW" ///
                      3 "Black male >1 MW"   4 "Black male <=1 MW"  ///
                      5 "White female >1 MW" 6 "White female <=1 MW" ///
                      7 "Black female >1 MW"  8 "Black female <=1 MW", replace
label define carros_l 0 "None" 1 "1 car" 2 "2 or more", replace
label define agua_l   1 "Piped into >=1 room" 2 "Piped to the property only" ///
                      3 "Not piped", replace
label define escol_l  0 "No schooling" 1 "Adult literacy" ///
                      2 "Incomplete primary" 3 "Complete primary" 4 "Incomplete secondary" ///
                      5 "Complete secondary" 6 "Incomplete higher" 7 "Complete higher", replace

label values sexo vuln_sexo sexo_l
label values racacor raca_l
label values regiao reg_l
label values capital cap_l
label values renda_faixa_2010 f2010_l
label values renda_sm_cat rcat_l
label values baixa_renda vuln_renda baixa_l
label values vuln_raca vraca_l
label values jeopardy jeop_l
label values grupo_interseccional grupo_l
label values renda_faltante exame_valido necessidade_complexa desenho_completo ///
    dup_suspeito amostra_intersec amostra_modelo simnao
label values aux23_televisao aux23_geladeira aux23_aparelhosom aux23_microondas ///
    aux23_telfixo aux23_telcelular aux23_maqlavarroupa aux23_maqlavarlouca ///
    aux23_computador aux23_internet aux23_bpc aux23_bolsafamilia ///
    aux23_outrosprogsociais simnao
label values aux23_carros carros_l
label values aux23_agua agua_l
label values aux23_escolaridade escol_l

label variable id_harm               "Unique harmonised identifier (year_originalid)"
label variable ano                   "SB Brasil survey year"
label variable id_original           "Id in the original database (2003 and 2010: row; 2023: codigo)"
label variable identifi_2003         "Original 2003 IDENTIFI (not unique)"
label variable dup_suspeito          "Record identical to a previous one (probable duplicate)"
label variable idade                 "Age in completed years"
label variable sexo                  "Sex (0 male; 1 female)"
label variable racacor               "Harmonised race/skin colour"
label variable racacor_orig          "Race/skin colour - original code"
label variable regiao                "Macro-region"
label variable uf                    "State (IBGE code)"
label variable cod_mun6              "Municipality - 6-digit IBGE code"
label variable mun_ano               "Municipality x year (level-2 id: year*1e6 + cod_mun6)"
label variable capital               "State capital (1) or other municipality (0)"
label variable renda_reais           "Monthly household income in R$ (2003 and 2023)"
label variable sal_min               "Reference minimum wage (R$)"
label variable renda_sm              "Household income in minimum wages (continuous; 2003 and 2023)"
label variable renda_faixa_2010      "Original 2010 household income band (QUEST_04)"
label variable renda_sm_cat          "Household income in MW - categories (exact cut-off)"
label variable baixa_renda           "Low income (<=1 MW)"
label variable renda_faltante        "Missing income"
label variable exame_valido          "Valid clinical examination"
label variable dentes_cariados       "No. of decayed permanent teeth (code 1) - OUTCOME 1"
label variable dentes_rest_carie     "No. of permanent teeth restored with caries (code 2)"
label variable dentes_cariados_total "No. of decayed + restored-with-caries teeth (sensitivity)"
label variable nt_2superf            "No. of teeth needing restoration of >=2 surfaces"
label variable nt_pulpar             "No. of teeth needing pulp treatment + restoration"
label variable nt_extracao           "No. of teeth needing extraction"
label variable necessidade_complexa  "Complex treatment need - OUTCOME 2"
label variable vuln_sexo             "Vulnerability: female sex"
label variable vuln_raca             "Vulnerability: Black race/skin colour (White/Black only)"
label variable vuln_renda            "Vulnerability: low income (<=1 MW)"
label variable jeopardy              "Jeopardy Index (0-3)"
label variable grupo_interseccional  "Intersectional group sex x race/skin colour x income"
label variable peso                  "Sampling weight (2010 BWGR_ET; 2023 wi_pesodel; 2003 not available)"
label variable estrato               "Stratum/domain unique across years (year*100 + estrato_orig)"
label variable upa                   "PSU unique across years (numeric)"
label variable estrato_orig          "Original stratum (2003 regiao*10+portemun; 2010 DOMINIO; 2023 estrato)"
label variable upa_orig              "Original PSU (2003 municipality; 2010 CLUSTER; 2023 setor)"
label variable desenho_completo      "Sampling weight available (1) or not (0)"
label variable amostra_intersec      "Complete cases for the intersectional analysis"
label variable amostra_modelo        "Complete cases for the models (+age and municipal income)"

order id_harm ano id_original identifi_2003 dup_suspeito idade sexo racacor ///
    racacor_orig regiao uf cod_mun6 mun_ano capital ///
    renda_reais sal_min renda_sm renda_faixa_2010 renda_sm_cat baixa_renda ///
    renda_faltante exame_valido dentes_cariados dentes_rest_carie ///
    dentes_cariados_total nt_2superf nt_pulpar nt_extracao necessidade_complexa ///
    vuln_sexo vuln_raca vuln_renda jeopardy grupo_interseccional ///
    rdpc_municipal rdpc_rank rdpc_percentil rdpc_censo ///
    peso estrato upa estrato_orig upa_orig desenho_completo ///
    amostra_intersec amostra_modelo
sort ano id_harm

********************************************************************
* 6. CHECKS (compare with the checking spreadsheet)
********************************************************************
tab ano
tab sexo ano, col
tab racacor ano, col missing
tab renda_sm_cat ano, col missing
tab necessidade_complexa ano, col missing
tab grupo_interseccional ano, missing
tab jeopardy ano, missing
tab dup_suspeito ano
tabstat dentes_cariados dentes_cariados_total, by(ano) stat(n mean sd)
tab amostra_modelo ano

* Expected counts (must match exactly)
assert _N == 30332
count if ano == 2003 & baixa_renda == 1
assert r(N) == 5796
count if ano == 2010 & baixa_renda == 1
assert r(N) == 866
count if ano == 2023 & baixa_renda == 1
assert r(N) == 1474
count if amostra_intersec == 1
assert r(N) == 15824 + 4919 + 4892
*------------------------------------------------------------------*
* 6.1 Examples of survey design declaration (by year)
*------------------------------------------------------------------*
* 2010 and 2023:
*   svyset upa [pweight=peso], strata(estrato) singleunit(centered)
*   svy, subpop(if ano==2010 & amostra_intersec==1): mean dentes_cariados, over(grupo_interseccional)
* 2003 (no weights; cluster and stratum only):
*   svyset upa, strata(estrato) singleunit(centered)
*   svy, subpop(if ano==2003 & amostra_intersec==1): mean dentes_cariados, over(grupo_interseccional)
* Multilevel models: level 2 = mun_ano (or cod_mun6), e.g.
*   menbreg dentes_cariados i.grupo_interseccional idade i.ano rdpc_percentil ///
*       if amostra_modelo==1 || mun_ano:

compress
save "$saida", replace
********************************************************************
* END
********************************************************************
