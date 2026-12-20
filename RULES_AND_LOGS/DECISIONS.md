# Decisions

- 2026-12-19: Spelling data reached through a single-file key SOURCE_SPELLING. Rationale: keeps the data dictionary limited to the one file used, without copying data into the project.
- 2026-12-19: Summary statistics saved and refit through lavH1(output = "lavMoments"), lavaan 0.7-3 or later. Rationale: one documented object carries cov, thresholds with th.idx, N, wls_v, and nacov, and reproduces WLSMV fits exactly.
- 2026-12-19: All lavaan WLSMV fits use information_bread = "expected". Rationale: lavaan 0.7-3 changed the default SE bread to observed information; expected matches Mplus and older lavaan, so cross-program comparisons reflect the data and model rather than this setting.
- 2026-12-20: Post title "Reproducibility Duplicaducibility: refitting a lavaan WLSMV model from its own summary statistics". Rationale: the match follows from the estimator; the post teaches the method.
- 2026-12-20: No privacy-preserving claim for saved summary statistics; the postscript on frequency tables carries the data-sharing discussion. Rationale: disclosure from nacov was not tested.
- 2026-12-20: SRMR and TLI differences between lavaan and Mplus are explained in the post by computed checks (srmr_check, tli_check), not guesses. Rationale: sources (Asparouhov & Muthen, 2018; Asparouhov, 2020; lavaan source) plus arithmetic on the results.
- 2026-12-20: Project published as public repo rnj0nes/Lavaan_Summary_Data, excluding FIGURES/, RENDER/, and REFERENCES/Muthen1983.pdf with its LLM_OUT extraction. Rationale: copyright on the paper and images; RENDER is scratch.
- 2026-12-20: Local data paths in committed Mplus .out files replaced with <MPLUS>/. Rationale: AGENTS.md forbids writing data locations into project files, and the repo is public.
