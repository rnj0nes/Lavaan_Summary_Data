# Session logs

## 2026-12-19: Blog post on lavaan summary data for categorical factor analysis

Opening instruction:

> This is a new blog post. Please prepare a driver/control pair. Please use the letter.css HTML output. I would like to show if/how to use Lavaan to save and then use summary data for categorical factor analysis. I would like to use the spelling data that can be found somewhere in the project /Users/rnj/Library/CloudStorage/Dropbox/Work/HCAP-R25-Best-Practices/WORK/Etudes/project.yml.
>
> Read REFERENCES/INSTRUCTIONS_delta_theta.md and REFERENCES/compare_delta_theta.R
>
> Do this:
>
> 1. Obtain the spelling data set. The spelling items are binary
> Loop over parameterization = [theta, delta] under WLSMV estimation:
>   a. Use Mplus to fit a factor model with categorical dependent variables
>   b. Use lavaan to estimate a categorical data single factor model with these data.
>   c. Save the sample statistics and NCOV (see example in REFERENCES folder)
>   d. Re-run the categorical data data factor analysis model using the summary statistics
>   e. prepare a table comparing parameters, estimates, standard errors, and model-fit statistics

### Decisions
- Analysis folder renamed from R/Analysis1 to R/Summary_Data. New files: 010-Fit-models.R (all model runs and tables), blog_Control.qmd (letter.css HTML), blog_Driver.R. letter.css, letter_css_scripts.html, and apa.csl copied into TEMPLATES/ from ~/DWork/GitHub/letter_css and the Dichotomania project.
- Spelling data reached through a new file key, SOURCE_SPELLING, pointing at HCAP-R25-Best-Practices/POSTED/DATA/SOURCE/spellingitems-women-expanded.csv (the file the Etudes scripts read). A single-file key rather than SOURCE pointed at the whole folder, so the data dictionary covers only the spelling file. N = 659, complete data, no ID variable (from the codebook .md and the Etudes Mplus .out).
- Model: one factor, u1-u4 (infidelity, panoramic, succumb, girder), WLSMV, factor variance fixed at 1, all loadings free; df = 2. The script warns if any run reports a different npar or df.
- lavaan updated 0.7.2 to 0.7.4. Summary statistics saved with lavH1(fit, output = "lavMoments") (new in 0.7-3) and refit with cfa(model, data = mom). The hand-built lavInspect route is kept as a check and shown in the post for older lavaan versions.
- lavaan 0.7-3 changed the WLSMV robust SE bread to the observed information, which made lavaan loading SEs depart from Mplus. All lavaan fits now use information_bread = "expected" (Rich's choice). The post explains the change and its implications without numbers.
- Prose claims about agreement (raw vs summary, delta vs theta, delta-to-theta conversion, TLI and SRMR differences) are computed and worded conditionally, so they cannot misstate Rich's actual results.

### Testing
- Code was never run on the spelling data. The full driver was tested on simulated data with the same column names and N in a scratch copy of the project (AGENTKIT_DATA_PATHS pointing at a throwaway paths file), then deleted. Raw vs summary lavaan differences were exactly 0 under both parameterizations; Mplus vs lavaan differed by about 2e-4 with information_bread = "expected".

### Open questions
- SRMR differs between Mplus and lavaan on the simulated data; the post marks the reason (which residuals are averaged) as a guess.
- Mplus TLI appears truncated at 1; inferred from output, not documentation.
- Cross-check after the real run: the Etudes theta run reported chi-square 0.197, df 2.

### Status
Current state: Driver, control, and analysis script are written and tested on simulated data; the post has not yet been rendered on the spelling data.
Next steps: Rich fills in SOURCE_SPELLING, DERIVED, WORK, SHARE_DATA, and MPLUS in ~/.agentkit/data_paths/Lavaan_Summary_Data.txt, runs R/Summary_Data/blog_Driver.R, and reviews the rendered post and the agreement numbers.

## 2026-12-20: Revise prose, close SRMR and TLI questions, add postscript and art

Opening instruction (summary): revise prose to the academic writing style; drop the "without seeing a single record" claim and replace it with a postscript on sharing a response-frequency table (Thissen Table 4.1 image); use AskMplus and AskLavaan to settle SRMR and TLI; rerunning Mplus and lavaan is fine; float a downsized Rockwell image right on page 1 (about 3 in tall) for self-contained HTML on S3; new title first.

### Decisions
- Title: "Reproducibility Duplicaducibility: refitting a lavaan WLSMV model from its own summary statistics". Rich's abstract added, with no citations; the Mplus summary-data point and its sources sit in the first section instead.
- Framing: the raw vs summary match follows from how limited-information estimation works. The post gives 2 uses (sharing a model's inputs; reusing step one across model sequences such as DIF and invariance testing). No privacy-preserving claim. The time-saving claim is hedged as untested.
- The post does not explain the title or the Rockwell image. Rich wants readers to work them out. The sentences explaining the joke, and the how-to sentence after them, were cut; the "settled before any code runs" paragraph now ends at 2 sentences. Claude offered an optional neutral bridge ("The method, not the result, is the subject of this post."); not added.
- The paragraph that announced "1 question" now states the question. Inline definitions added for y*, thresholds, information matrix, saturated model, TLI, and SRMR.
- SRMR settled: both programs square the same correlation residuals. lavaan's default categorical srmr is srmr_bentler_nomean (lavaan source comment), dividing by p(p+1)/2 = 10; Mplus 8.1+ adds category-probability residuals and drops the diagonal (Asparouhov & Muthen, 2018, eq. 18), dividing by 14. Checked on the 2026-12-19 results: sum of squares 5.53e-4 in both; sqrt(S/10) = 0.0074 (lavaan), sqrt(S/14) = 0.0063 (Mplus). Counts are Claude's reading of the sources; the arithmetic confirms them.
- TLI settled: current Mplus bounds TLI at 0 and 1 (Asparouhov, 2020, Mplus Discussion). Unbounded Mplus TLI from the baseline chi-square (178.027, 6 df) is 1.031, matching lavaan.
- These resolve the 2026-12-19 open questions on SRMR and TLI. The 2026-12-19 cross-check also passed: Mplus reported chi-square 0.197 on 2 df, as in the Etudes theta run.
- Mplus summary data: for categorical outcomes only a correlation matrix can be analyzed (User's Guide ch. 15); a weight matrix is also needed and Mplus requires raw data (L. Muthen, 2009).
- 010-Fit-models.R: new srmr_check and tli_check tables saved to RESULTS. blog_Control.qmd: the wls_v = 1/diag(nacov) remark is computed (wv_match), not asserted.
- Limited information defined in the first section, after Muthen (1983): estimators that use only univariate and bivariate information (thresholds, tetrachorics) versus full-information ML on the whole response-pattern table; the weight matrix uses up to fourth-order moments; equivalent for continuous normal indicators. Postscript now names the frequency table as the full information. Abstract reads "limited-information least squares factor models" (Rich's choice: limited information names the data the estimator uses, least squares names the fit function; limited information is not always least squares). muthen1983 added to bibliography.bib (PDF and extracted text in REFERENCES/; no DOI added because none was verified).
- Page 1 image replaced with Rich's Gemini-modified Rockwell (FIGURES/rockwell-triple-self-portrait-modified.jpg, 454 x 576, 57 KB, from Gemini_Generated_Image_67348746ae4dda88.jpeg, 2.7 MB). Credit line (Rich chose wording that matches the Thissen note): "Modified with Google Gemini, without permission, from Norman Rockwell, Triple Self-Portrait (1960). (c) SEPS." Rights holder per the Norman Rockwell Museum: (c)1959 SEPS, licensed by Curtis Publishing. Alt text describes the change for screen-reader users (Rich confirmed). The earlier rockwell-triple-self-portrait.jpg is no longer used.
- Notes section added before References (hand-built, linked as Notes 1 and 2 from the end of the limited-information paragraph). Note 1: least squares as a fit function (eq. 17 of Muthen, 1983), ULS/GLS/WLS/DWLS, what s holds for continuous vs categorical items, ML discrepancy, ADF in brief, and why ML/least squares are defaults rather than rules. Note 2: Mplus categorical ML gives no chi-square/CFI/TLI/RMSEA/SRMR because moments are not sufficient under numerical integration (L. Muthen, 2016); TECH10 (B. Muthen, 2019); frequency-table chi-square, not useful past 8 items (L. Muthen, 2007); continuous ML contrast; flexMIRT M2-based RMSEA and TLI (also G2/X2 TLI; no CFI found; Houts & Cai, 2024, pp. 46-47); mirt M2() limited-information TLI and CFI; Mplus had M2-type testing on its to-add list in 2012 (B. Muthen, 2012), no later statement found, so 'possible but not implemented' is stated as our reading. Added references: maydeuolivares2005 (DOI from a secondary listing), cai2013 and houts2024 (from the flexMIRT manual), chalmers2012, muthen2007, muthen2012, muthen2016, muthen2019.
- References checked against PDFs in REFERENCES/ (Cai2013, Chalmers2012, Houts2024, Maydeu-Olivares2005): Cai & Hansen DOI added (10.1111/j.2044-8317.2012.02050.x); Maydeu-Olivares & Joe DOI confirmed; Chalmers (2012) JSS 48(6) confirmed, no DOI in the PDF so none added; Houts & Cai title page confirms User's Manual Version 3.7, June 2024, release-candidate manual. Note 2 sparse-table claim reworded to Cai & Hansen's statement (better Type I error control than full-information tests); link added to mirt's M2() help page. Forum posts (muthen2007, 2012, 2016, 2019) not saved as PDFs.
- Data and model section: df = 2 sentence qualified for Mplus version 6 and later; earlier versions estimated WLSMV df from the data (L. Muthen, 2010-06-21, Mplus Discussion 'WLSMV' thread; Asparouhov & Muthen, 2010). muthen2010 added to bibliography.bib.
- YAML gains description and keywords. Google ignores the keywords meta tag in ranking; the description may be used for search snippets.
- Thissen Table 4.1 marked "reproduced without permission" in the text and the figure caption.
- .gitignore now excludes every PDF in REFERENCES/ (REFERENCES/*.pdf and *.PDF, replacing the single Muthen1983.pdf line) and REFERENCES/LLM_OUT/ (plus the llm_out spelling). git check-ignore confirms all 5 PDFs and the extracted text are ignored.
- Figures in use: FIGURES/rockwell-triple-self-portrait-modified.jpg (see above); FIGURES/thissen-1993-table-4-1.png (950 px, 8-level grayscale, 140 KB, from Thissen_1993_Table_4-1.png). Originals kept. Unused: FIGURES/rockwell-triple-self-portrait.jpg (downscaled unmodified painting); Claude cannot delete files, so Rich may remove it.
- bibliography.bib: added today asparouhov2018, asparouhov2020, cai2013, chalmers2012, houts2024, maydeuolivares2005, muthen1983, muthen2005, muthen2007, muthen2009, muthen2010, muthen2012, muthen2016, muthen2019, rosseel2018. Every key cited in blog_Control.qmd is defined, and no key is duplicated.

### Testing
- New R code (srmr_check, tli_check, wv_match) was written without R in the agent workspace; its arithmetic was first checked in Python against the 2026-12-19 results and the Mplus .out files.
- Rich re-rendered at 15:13 local (RENDER/Summary_Data_blog.html, REPORTS/Summary_Data_blog_2026-12-20.html). The new code ran. srmr_check: formula values match the reported SRMR to about 4e-9 in both programs and both parameterizations (lavaan 0.007439 with 10 elements; Mplus 0.006286 with 14). tli_check: unbounded Mplus TLI 1.0314 vs lavaan 1.0315; Mplus reports 1. Rendered text shows the computed branches (SRMR reproduced, TLI matches lavaan, wls_v reciprocal check held, raw vs summary agree to machine precision, conversion holds). Notes 1 and 2 render with their anchors; the image is embedded; the keywords and description meta tags are in the HTML head.

### Open questions
- Thissen table has cells with counts of 0 and 1 (e.g., pattern 001 with girder = 1: 1 man, 0 women); the postscript notes these pose no risk for spelling items and advises a small-cell check for sensitive items.
- The Mplus rerun restored the local data path in R/MPLUS_OUTPUT/Summary_Data_spelling/*.out (lines 11 and 65 of spelling_delta.out); redact to <MPLUS>/ before committing, as the GitHub session noted.
- slotSampleStats reuse (lavaan) seen only in search snippets; left out of the post.

### Status
Current state: All of today's revisions (prose, abstract, limited-information paragraph, Notes 1 and 2, df qualification, modified image, Thissen figure, SRMR/TLI checks, references) are written and rendered; the computed checks passed.
Next steps: Rich reads the rendered post for layout (page 1 image wrap, Notes page) and wording; then, before the next GitHub commit, redacts the data path in the Mplus .out files; then posts the HTML to S3.

## 2026-12-20 (later): Publish project to GitHub

Opening instruction (summary): post the whole project to the new repo rnj0nes/Lavaan_Summary_Data before posting the blog; probably leave out FIGURES.

### Decisions
- Public repo https://github.com/rnj0nes/Lavaan_Summary_Data created; one commit (049ea2d) on main. Lavaan_Summary_Data/ is now its own git repo nested inside the BlogPosts repo, which does not track it.
- .gitignore excludes FIGURES/, RENDER/, .quarto/, project.yml.bak, .DS_Store, REFERENCES/Muthen1983.pdf and REFERENCES/LLM_OUT/ (copyrighted paper and its full text), and data-format extensions.
- REPORTS/*.html published by Rich's choice, although they embed the Rockwell and Thissen images and contain some /Users paths.
- Mplus .out files in R/MPLUS_OUTPUT/Summary_Data_spelling/ kept, with the local data path replaced by <MPLUS>/ in the working files themselves. A rerun of Mplus will restore the real path; redact again before committing.
- TEMPLATES/reference_*.docx scrubbed with _AgentKit/scrub_reference_docs.py before publishing, as AGENTS.md requires.
- SESSION_LOGS.md was published as is; it names the Dropbox HCAP-R25 Etudes path.

### Open questions
- Resolved the same day: gh reinstalled from the Apple-silicon Homebrew (/opt/homebrew/bin/gh, 2.108.0, arm64); a clone through gh now works. Other Intel Homebrew packages under /usr/local may still need the same move.
- Resolved the same day: sess 3.6.0 installed in the main R library (/Library/Frameworks/R.framework/.../library), matching vscode-R 3.6.0.
- project.yml links: github is still empty; fill in the repo URL if wanted.

### Status
Current state: The project is public on GitHub without FIGURES or the Muthen (1983) PDF; the blog post itself is not yet posted.
Next steps: Post the blog; redact the data path in the Mplus .out files again after any Mplus rerun, before committing.
