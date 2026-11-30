# SB Brasil 2003–2010–2023 Harmonized Database (Adolescents 15–19 years)

Stata code to harmonize the 2003, 2010, and 2023 SB Brasil national oral health surveys into a single stacked database for adolescents aged 15 to 19 years.

## What the code does

Starting from the three original SB Brasil databases, `code/01_harmonization.do` creates `sbbrasil_harmonizado_2003_2010_2023.dta` with:

- sex, race/skin color, age, macroregion, state, and municipality (6-digit IBGE code)
- household income in multiples of the minimum wage in force in each survey year
- decayed permanent teeth and normative treatment needs (WHO criteria)
- sampling design variables (weights, strata, and primary sampling units)
- municipal per capita household income from the Demographic Census (2000, 2010, 2022) and its percentile position
- flags for probable duplicate records and complete cases

The original databases are not modified. Variable names are in Portuguese.

## Data

The original databases are publicly available from the Brazilian Ministry of Health and are **not** redistributed here:
https://www.gov.br/saude/pt-br/composicao/saps/brasil-sorridente/sb-brasil/dados

`data/` contains the municipal per capita household income table (`rdpc_municipal_sbbrasil.dta` and `.csv`) required by the code, with income values from the Brazilian Demographic Censuses (2000, 2010, 2022). `code/00_extract_municipal_income_table.do` documents how this table was extracted.

## How to run

1. Download the three SB Brasil databases.
2. In `code/01_harmonization.do`, set `global pasta` to your project folder and check the file paths.
3. Run the do-file in Stata (version 14 or later).

## Articles using this database

- Batista ACB, Galiza TCO, Ferrarezi GL, Malateaux G, Mesquita AMM, Soares FC. Two decades of intersectional inequalities in untreated caries among Brazilian adolescents. *Submitted.* Analysis code: https://github.com/ORGANIZATION/sbbrasil-intersectional-caries-2026

## How to cite

If you use this code, please cite it using the DOI shown in the Zenodo badge / "Cite this repository" button.

## License

MIT License (see `LICENSE`).

## Contact

Fernanda Cunha Soares — Fernanda.soares48@docente.unip.br
