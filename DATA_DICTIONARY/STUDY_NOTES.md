# Study notes

Written by hand. The generated files in this folder describe each data file's
structure and distributions. This file holds what they cannot: study design,
which variables are outcomes and exposures, how waves map to dates, sample
restrictions, and known data problems.

## Spelling data (SOURCE_SPELLING)

Thissen, Steinberg, and Wainer (1993, Table 4.1). Four words from a verbally
administered 100-word spelling test given to 659 undergraduates (285 men, 374
women) at the University of Kansas. The 4 words were chosen for comparable
discrimination. Each item is scored 1 for a correct spelling and 0 otherwise.

| Variable | Mplus name | Meaning |
| --- | --- | --- |
| infidelity | u1 | Spelled correctly (0/1) |
| panoramic | u2 | Spelled correctly (0/1) |
| succumb | u3 | Spelled correctly (0/1) |
| girder | u4 | Spelled correctly (0/1); suspected sex-related DIF |
| women | | 1 = woman, 0 = man |

The CSV has variable names in the first row and one row per person (the 16
response patterns by sex expanded to 659 rows). No ID variable. Complete data:
prior Mplus runs in the Etudes project report 1 missing-data pattern and N =
659. Source of these notes: the codebook
`HCAP-R25-Best-Practices/POSTED/DATA/SOURCE/spellingitems-women-expanded.md`.
