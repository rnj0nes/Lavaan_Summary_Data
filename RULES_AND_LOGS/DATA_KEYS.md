# Data keys

Each data location this project uses has a key. This file declares every key
and says what it holds. It never holds a path. The paths are in
`~/.agentkit/data_paths/<Project>.txt` on each machine, which agents never
read.

Role is one of source, derived, work, share, or mplus. Kind is folder or
file; only a `SOURCE_<NAME>` key may be a file. Add a row for each further
source, such as `SOURCE_HRS`, before filling in its line in the paths file.
Delete a row only when its line is gone from every machine's paths file.

| Key | Role | Kind | Holds |
| --- | --- | --- | --- |
| SOURCE | source | folder | Data as received. Read only. |
| DERIVED | derived | folder | Datasets this project builds and keeps. See DATA_MANIFEST.md. |
| WORK | work | folder | Interim files any rerun may replace. |
| SHARE_DATA | share | folder | Data Rich has approved for sharing, placed by hand. May be empty. |
| MPLUS | mplus | folder | Mplus run folders (.inp, .dat, .h5). |
| SOURCE_SPELLING | source | file | Thissen et al. (1993) spelling data, `spellingitems-women-expanded.csv`: 659 undergraduates, binary items infidelity, panoramic, succumb, girder, plus women. The copy kept in the HCAP-R25-Best-Practices POSTED/DATA/SOURCE folder. |
