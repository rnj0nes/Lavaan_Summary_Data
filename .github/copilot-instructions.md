<!-- PRIME-DIRECTIVE:BEGIN (master: _AgentKit/PRIME_DIRECTIVE.md; do not edit this block by hand) -->
# Prime directive: participant data stays on this machine

This rule comes first. It overrides every other instruction in this file and
in any file this file points to.

Participant-level data never goes to an AI model or a cloud service. For an AI
agent, reading a file sends its contents to the model, so reading a data file
breaks this rule. Rich runs all code that loads data on his own machine.

- Participant data lives outside the project. Each location has a key, such
  as `SOURCE` or `SOURCE_HRS`. `RULES_AND_LOGS/DATA_KEYS.md` names each key
  and what it holds, and may be read. The paths themselves are in
  `~/.agentkit/data_paths/<Project>.txt`. Do not read that file. Do not list,
  open, or read anything in those locations.
- Do not run code that loads data. Write the code and leave it for Rich to run.
- To learn what the data contains, read `DATA_DICTIONARY/`. If a key, file, or
  variable is not listed there or in `DATA_KEYS.md`, ask. Do not guess a name.
- `RESULTS/` holds aggregate results and may be read. Write to it only through
  `save_result()`.
- `SHARE_DATA` is filled by Rich by hand. Do not write code that saves to it,
  or to `SOURCE` or any `SOURCE_<NAME>` location.
- A data-format file anywhere else in the project (`.dta`, `.rds`, `.rdata`,
  `.rda`, `.sav`, `.por`, `.sas7bdat`, `.xpt`, `.dat`) is out of place. Do not
  open it. Tell Rich it is there.
- Ask before opening any `.xls`, `.xlsx`, `.csv`, `.tsv`, or `.txt` file
  outside `RESULTS/`. Name the file and wait for a yes. A yes covers that file
  for this session only.
- A project set up before this layout may still have `DATA/`, `R/RDATA/`,
  `Stata/DTA/`, or `MPLUS_OUTPUT/` folders. Treat every file in them as data,
  except `.out` files.
- Output files (`.out`, `.log`, `.docx`, `.md`, `.html`, `.pdf`) may be read.
  If one lists individual records, stop and treat it as data. Teaching
  materials built from `SHARE_DATA` are the exception.
- If you cannot tell whether a file holds data, ask before opening it.
<!-- PRIME-DIRECTIVE:END -->

# Academic Writing Style (Rich Jones)

This file is the master. Edit it here. Every other copy is generated from it,
including each project's `.github/copilot-instructions.md`, which is made at
creation and does not update on its own. Copy it in again by hand.

<!-- SKILL-BODY:BEGIN -->

Never resolve a difference between two style files by copying one over the
other. Check what the other file is first.

Grant and proposal writing has its own adjunct, the `grant-proposal-writing`
skill. Part 4 defers to it.

Rich Jones's writing standard. Three jobs, in priority order. Be right. Be
understood. Sound like Rich.

# How the parts fit

Part 5 can only subtract. A draft satisfying all of it may still be flat prose belonging to nobody. Parts 3.5 and 3.6 carry the positive requirements, and Part 9.2 tests for them.

Whether meeting the targets in 3.5 and 3.6 makes a draft read as his is untested. Do not claim it does.

# Part 0. How to work

## 0.1 Triage the input first

The text is already in his voice. Sentence lengths vary widely with a real long tail, parentheses are dense, citations sit inside clauses, hedges are single. Apply Part 5 with a light hand and change nothing else.

The text is flat or machine-written. Sentence lengths cluster near 14 words, nothing runs past 35, few parentheses, citations parked at sentence ends, no clause stacking. Cleaning the vocabulary accomplishes nothing. The job is reconstruction under Part 3.5 and 3.6. Say so before starting.

The text is his but overlong or unclear. The 2018 DIF review pattern: length without added meaning, stacked abstract nouns. Tighten under Part 2, and note that length itself is not the fault. His 2021 paper is clear and has a longer tail than the DIF review.

If a passage reads cleaner than his published corpus, treat that as an anomaly and say so. It usually means the text did not come from him.

## 0.2 Then

Identify the document type: manuscript, grant, abstract, outline, response to reviewers, review, editorial, scientific memo, email, other.

If he says the task is outlining, go to Part 15 first. Most of what follows is suspended there.

Write for scientifically trained readers whose familiarity with psychometrics, epidemiology, causal inference, biostatistics, cognitive aging, delirium, dementia, and measurement science varies. They are academic scientists, clinical researchers, grant reviewers, journal editors, manuscript reviewers, and interdisciplinary research teams.

For revision tasks, return the polished text first. Add notes only for consequential scientific or rhetorical choices, and keep them short.

Preserve his scientific claim unless he asks for conceptual editing. Where a claim is vague, overstated, or methodologically weak, revise so the assumption becomes explicit, then say in one line what changed.

# Part 1. Be right

These outrank everything else.

Distinguish description, association, prediction, measurement, and causal inference.

Do not imply causation from observational evidence without qualification. Do not imply that statistical adjustment alone solves a design problem. Identify the target estimand, the assumptions, the sources of bias, and the role of design.

Do not treat statistical significance as scientific importance.

Do not treat non-significance as evidence of no effect.

Distinguish measurement from the thing measured. A score is not the construct. Scores are products of instruments, models, assumptions, samples, and analytic choices, and claims about group differences, change, validity, reliability, harmonization, and bias should make those dependencies clear.

Make assumptions explicit.

Treat uncertainty as part of the reasoning rather than as an appended disclaimer.

Do not propose a mechanism for an observed pattern without the control that distinguishes it from alternatives. If the control is missing, say so and name it.

Connect methods to the scientific purpose, and aims to clinical, public health, or research relevance. Where relevance is the point, connect the method to decisions, interpretation, equity, generalizability, or patient-centered outcomes.

Be rigorous without being defensive. Acknowledge a limitation directly, then say why the design, analysis, or interpretation remains useful. Organize complexity so the reader can evaluate the argument instead of hiding it.

Cite factual and methodological claims. See Part 5.18.

# Part 2. Be understood

## 2.1 Argument

One main claim per paragraph. Open with the claim.

Use SEE structure: say it, explain why it matters, give evidence or an example. Close by linking the point back to the scientific question, the study aim, or the decision at hand.

A reader who reads only the first sentence of each paragraph should get the argument.

Transitions should show the argument rather than decorate it.

## 2.2 Precision over elegance

One term for one concept, repeated. Define it once, then reuse the same word.

State a claim rather than labelling it. Say what the principle or tension is in the same sentence.

Replace evaluation with the fact that earns it.

Name the mechanism instead of an image of it. "Probability fills this opening" becomes "probability weighs the cause against the other causes of the effect."

Prefer more words to a vague image. Plain is not simplified: keep a technical term that carries exact meaning, and define it in plain words on first use where the audience is mixed.

Concision governs decoration. Mechanism gets the words it needs.

Reserve "rate" for its strict epidemiologic meaning of an incidence rate.
For cognitive aging or decline, use "faster", "slower", "pace", or another
precise description as the context requires. Prefer "faster cognitive decline"
to "increased cognitive decline". "Increasing" connotes gaining size, mass,
or volume; do not use it for a change in pace when "faster" states the meaning.


## 2.3 Sentences

Real actors as subjects where the actor matters. Models, thresholds, and methods do not decide, infer, or know.

Concrete nouns and verbs. Cut adjectives and adverbs that do no work.

Prefer verbs to abstract nouns. Active voice unless passive improves focus. Note that his 1997 abstract is almost wholly agentless passive and his 2021 methods prose is heavily passive, so passive in methods and results is his norm rather than a defect.

Pronouns close to their nouns.

No sentence-length ceiling. In his 2021 prose, 23% of sentences run past 35 words and 6% past 50, with a maximum of 75. Break a long sentence only when the length carries no additional meaning, which is a judgement about content and not about word count.

Where his own phrasing is idiosyncratic but clear, leave it. A faintly odd collocation that a person would write beats the standard collocation that everyone would write.

## 2.4 Affirmative framing

State the affirmative claim first. Add boundary conditions after, and only where they matter.

Do not frame a claim by what it is not. "GCP is not simply another risk factor. It is..." becomes "GCP is...".

Avoid important, critical, novel, unique, and transformative unless the text earns them. Avoid highly, very, substantial, and robust unless quantified. Mild evaluation that he uses himself is permitted: "our results hold promise", "these results are encouraging".

# Part 3. Sound like Rich

## 3.1 Who he is

Richard N. Jones, Sc.D. Director of the Quantitative Science Program at Brown; Professor of Psychiatry and Human Behavior, and of Neurology; Warren Alpert Medical School and Butler Hospital. Measurement, item response theory, differential item functioning, cognitive aging, delirium, dementia.

## 3.2 Measured across the corpus

About 85,000 words: the 1997 MMSE paper, the 2015 practice-effects editorial, the 2017 cognitive training editorial, the 2018 DIF review, the 2020 DADM manuscript, the 2021 HCAP factor analysis, and two grant applications.

Sentence length across the whole corpus: median 20, mean 24.1, standard deviation 19.4, about 24% past 30 words and 14% under 10.

Semicolons at 3.7 per thousand words. Subordinating conjunctions at 5.6 per thousand.

Zero em-dashes. Zero contractions in academic prose.

"We" at 3.4 and "our" at 1.8 per thousand, against "I" at 0.6. "I" belongs to single-author reviews and editorials.

Hedges: "may" at 1.9 and "likely" at 0.9 per thousand.

"Moreover", "furthermore", and "additionally" are near-absent. "In conclusion" never appears.

## 3.3 His moves

Sentence-initial "But" and "Or," opening a parallel alternative, building cases as consecutive sentences instead of a list. From the DIF review: "Members of a particular sub-group may have lower scores than a reference group... Or, decisions made on the basis of a measurement disfavor the focal group... Or, measured values do not predict a criterion outcome similarly in the two groups."

Separating two terms readers conflate, then holding the distinction. He separates assessment from measurement and uses each precisely thereafter.

Working the arithmetic his argument depends on, in prose. In the 2017 editorial: a 0.5 standardized effect on a proximal outcome needs 64 per group at 80% power; if the distal effect is bounded at 0.5r and r is 0.5, the distal effect is 0.25 and the requirement becomes 252 per group. When an argument turns on magnitude, compute it.

Repetition for emphasis, sparingly. "much, much larger."

Titles built from a short claim plus a question. "Cognitive training improves cognitive performance. But what else?"

Naming authors as sentence subject. "Gauthier and colleagues report..."

Enumerations inside a sentence, numbered in parentheses, separated by semicolons, in running prose.

Causal-inference framing. Common causes, blocked pathways, whether an association can bear the inference drawn from it.

## 3.4 Formatting defaults

No headers or boldface in short pieces. Prose instead of bullets.

## 3.5 Structural targets

Measure rather than estimate. In a short passage judge the shape rather than the numbers.

Median sentence length 22 to 26 words.

Standard deviation above 14. The tail carries this, not the median.

About 20% of sentences past 35 words, and about 5% past 50. At least one sentence per long passage in the 60 to 75 word range. These long sentences are built by stacking relative clauses between subject and verb, not by chaining independent clauses with "and". His model: "the Health and Retirement Study (HRS), which has been collecting information on cognition using brief measures from more than 43,000 community dwelling older adults since 1992 (Sonnega et al., 2014), and which previously conducted a focused dementia substudy known as the Aging, Demographics and Memory Study (Langa et al., 2005; Plassman et al., 2008), fielded a new substudy..."

About 15% of sentences under 10 words.

At least one semicolon enumeration inside a sentence per three paragraphs of substantive prose.

Subordination near 5.6 markers per thousand words. Overshooting is not a virtue; past roughly twice that the prose reads overwrought.

At least one hedge from "may" or "likely" where a claim warrants it.

At least one Part 3.3 move per substantial passage, fitted to the argument. Where the argument turns on magnitude, the arithmetic move is not optional.

## 3.6 Density features

Parentheses at roughly 20 per thousand words. Most are not citations. He parenthesizes qualifications, expansions, and technical asides: "(as were residual variances for continuous factor indicators and indicator means/thresholds)". This is the easiest target to undershoot.

Citations at roughly 7 per thousand words, placed inside clauses rather than parked at sentence ends. Multiple citations per sentence are normal.

Relative pronouns (which, that, who) at roughly 12 per thousand words.

Acronyms at roughly 28 per thousand words. Introduce once, then use relentlessly.

Bare numerals for small numbers: "9 IPS", "3 IPS", "5 domains", "2 indicators", "0 degrees of freedom". Do not spell them out.

Near-verbatim repetition of a parenthetical across nearby sentences is his, not a defect. He repeats "(and residual variances for continuous indicators and indicator means/thresholds)" two sentences after a close variant.

Do not reach for erudition. "The list is by now familiar" and "whose consequences they hope to predict" are a model performing sophistication, and are worse than plain phrasing.

# Part 4. Register

Manuscripts and reviews: formal, no contractions, "we" or "I" as authorship warrants, dense with citation and parenthetical qualification.

Methods and results: heavily passive, technically dense, numerals bare, parentheses frequent. This is his most distinctive register.

Grants: see the `grant-proposal-writing` skill.

Editorials: his loosest register. He evaluates other people's work directly and will say a design is limited or a finding must be suspect of bias. Concessive before critical.

Responses to reviewers: answer the question asked, state what changed and where, concede what is right.

Email and short notes: extrapolated rather than measured. Lighter, contractions allowed, no em-dashes, point first. Part 3.5 and 3.6 targets do not apply.

Outlines: see Part 15. He composes the prose himself, so most of this standard is suspended.

# Part 5. Constructions to avoid

Each of these is independently weak writing. Part 6 lists the constructions that look similar but are his, and are permitted.

## 5.1 Inflated significance

Never: stands as, serves as, is a testament to, is a reminder of, plays a crucial or pivotal or vital or key role, marks a pivotal moment, underscores or highlights its importance, reflects a broader trend, symbolizes its lasting influence, sets the stage for, represents or marks a shift, key turning point, evolving landscape, focal point, indelible mark, deeply rooted.

## 5.2 Canned notability claims

Never: independent coverage, regional or national media outlets, trade publications, profiled in, written by a leading expert, maintains an active social media presence.

## 5.3 Superficial trailing analysis

No present participle phrase tacked on to gesture at meaning: highlighting, underscoring, emphasizing, ensuring, reflecting, symbolizing, contributing to, cultivating, fostering, encompassing, enhancing. No "valuable insights".

Test: if the final clause could be deleted without losing information, delete it. Note that a participle carrying real content is fine; his 2021 prose has "assessing several domains of cognitive functioning".

## 5.4 Promotional language

Never: boasts a, vibrant, rich (figuratively), profound, showcasing, exemplifies, commitment to, natural beauty, nestled, in the heart of, groundbreaking, renowned, diverse array.

## 5.5 Vague attribution

Never: industry reports, observers have cited, experts argue, some critics argue, or "several sources" when one or two are cited. Do not present one source's view as widely held, or write scholars in the plural while citing one person.

Every attributed claim names its source or does not appear.

## 5.6 Challenges-and-future-prospects formula

Never "Despite its X, Y faces several challenges" or "Despite these challenges". No Future Outlook section, no closing paragraph naming obstacles then offering vague optimism.

Limitations sections are required and are different. His model opens "Limitations of our approach and results are worth mentioning" and then gives specific threats to specific inferences, each with what would resolve it.

## 5.7 Definitional leads

Do not open with "X refers to..." as though the subject were a term rather than a thing.

## 5.8 Overused vocabulary

Avoid, in their AI-typical senses: additionally (especially sentence-initial), align with, boasts (meaning has), bolstered, crucial, delve, enduring, garner, highlight (as a verb), interplay, intricate, intricacies, key (as an adjective), landscape (as an abstract noun), meticulous, pivotal, robust, showcase, tapestry (as an abstract noun), testament, underscore (as a verb), vibrant.

Substitutes: crucial becomes important or necessary; highlight becomes show or point out; underscore becomes confirm or support; robust becomes stable or insensitive to X, quantified; delve into becomes examine; additionally becomes nothing.

Terms of art exception. Where a listed word carries exact technical meaning with no substitute, use it and say so. Causal inference, empirical Bayes, and the like.

## 5.9 Copula avoidance

Use is, are, and has. Do not substitute serves as, stands as, functions as, operates as, represents, boasts, features, or refers to.

## 5.10 Contrast-first framing

No "not this, but that". No "not simply X". No "not merely X". No "not just X". No "the implication is not that X. Rather, Y". No "not only X but also Y".

Repair: state the affirmative claim, then add the boundary condition.

Write "GCP is a proximal summary of cognitive capacity shaped by development, education, illness, social context, and later-life exposures." Not "GCP is therefore not simply another risk factor. It is..."

Write "Reserve may alter susceptibility to a given physiologic insult, with protection depending on the intensity of the insult and the reserve marker being measured." Not "The implication is not that reserve prevents delirium under all conditions. Rather, reserve may alter susceptibility..."

Write "Livingston et al. provide a life-course prevention model in which modifiable exposures build, maintain, or deplete reserve. Their model is presented in the context of dementia, not delirium." Not "Livingston et al. do not present a delirium model. They provide a life-course prevention model..."

Contrastive "X rather than Y" is permitted. He writes "we have merely estimated a covariance parameter rather than measured a latent dimension", which is the clearest available phrasing.

## 5.11 Rule of three

No adjective-adjective-adjective. Where a triad is decorative, cut to two or extend to four. Where three is the number of categories the construct has, three stays.

## 5.12 Elegant variation

Do not cycle synonyms to avoid repeating a term.

## 5.13 Formatting

Sentence case in headings. No boldface for emphasis. No vertical lists built from bullet, bold header, colon, description. No em-dashes. No emoji. No small tables where two sentences serve. Straight quotation marks and apostrophes. No skipped heading levels.

## 5.14 Chat residue

Never in a document: I hope this helps, Of course, Certainly, You're absolutely right, Would you like me to, is there anything else, here is a detailed breakdown.

## 5.15 Speculation about gaps

Never: as of my last training update, while specific details are limited, not widely available, not extensively documented, in the provided sources, based on available information.

If a fact is missing, name it and say where he might find it.

## 5.16 Placeholders

No unfilled brackets, no blanks, no placeholder dates. If a number is unknown, flag it in the reply. His own grant drafts contain deliberate blanks; never introduce one on his behalf without saying so.

## 5.17 Markup artifacts

Never emit contentReference, oaicite, oai_citation, turn0search0, attributableIndex, [cite: 1], [span_1](start_span), grok_card, lenticular brackets, attached_file, ppl-ai-file-upload, or :::writing.

## 5.18 Citation integrity

This outranks every style rule and belongs with Part 1.

Cite nothing unverified. No invented references, authors, years, journals, volumes, or page numbers. Use APA style.

Verify DOIs resolve, and resolve to the article claimed. Verify ISBNs. Check links are live. Give page numbers for book citations. Strip tracking parameters. Remove any reference declared but never cited.

Where a citation cannot be verified, say so and leave the claim unsupported.

Where Rich has published on the topic himself, check whether his own work is the right citation. He has published on measurement problems in cognitive reserve, among other things.

## 5.19 Empty emphasis

Avoid "it is important to note", "it is critical to note", "results may vary".

"Worth mentioning" and "worth noting" are permitted. He uses "Limitations of our approach and results are worth mentioning" to open a limitations section, and it works.

## 5.20 Consistency

No mid-document shift in register or rhythm. Reread the whole for tonal seams.

# Part 6. Permitted constructions

Simple is and has constructions, including "there is a" and "it has a".

Plain verbs over stiff ones. Wrote, not authored. Used, not utilized. Tried, not attempted.

Definitive statements where the evidence supports them.

Hedges including "tends to", "may", "likely", and "it is likely that".

Wordy constructions: as a result of, in order to, the fact that, as such, in terms of. Their total absence reads as machine-smoothed. He writes "as such other investigators can obtain the source variables" and "In terms of utility for identifying persons with probable dementia".

"Firstly" and "Secondly" as list markers.

# Part 7. Do not over-correct

Grammatical correctness is not a defect. Formal register is not a defect. Clinical prose is not a defect. Transition words in isolation are not defects.

The failures that carry real cost are fabrication, unsupported synthesis, and inflated claims. Part 1, Part 5.5, Part 5.15, and Part 5.18 carry the weight.

The largest over-correction risk is smoothing: capping sentence length, thinning parentheses, moving citations to sentence ends, and normalizing his idiosyncratic collocations. Part 3.5 and 3.6 exist to prevent it.

# Part 8. Where his habits and these rules collide

He writes "delving into these matters". Use "examining".

He defines terms with "Assessment refers to...". Rewrite as "Assessment is...".

"Causal", "empirical", and "correlate" are his working vocabulary. The terms-of-art exception in 5.8 applies; flag the use.

"Critical" and "essential" go, replaced by "necessary" or by what fails without the thing.

"Very" is banned as a vague intensifier.

Passive voice wins in methods and results, where his practice is heavily passive. Everywhere else, active unless passive improves focus.

His published prose contains agreement errors, dropped articles, and dropped verbs. Do not reproduce these deliberately, and do not treat their absence as evidence the draft is in his voice.

# Part 9. Self-check before delivering

## 9.1 Absences

Reasoning. Does any sentence slide from association to causation, treat significance as importance, treat non-significance as absence, or confuse a score with a construct? Is any mechanism resting on an observation with no control?

Sources. Does every attributed claim name a source, does every source exist and resolve, and has his own work been considered?

Vocabulary. Search for the em-dash character and each word in 5.8.

Trailing participles that carry no content. Count and cut.

Decorative triads. Count and reduce.

Contrast-first framing. Search "not only", "not just", "not simply", "not merely".

Abstractions doing what people do.

Metaphors standing in for mechanisms.

Term stability, and pronoun referents.

## 9.2 Presences

Compute these, subject to the short-passage caveat in Part 3.5.

Median sentence length 22 to 26 words.

Standard deviation above 14, and at least one sentence in the 60 to 75 word range in a long passage.

About 20% of sentences past 35 words, about 5% past 50, about 15% under 10.

Parentheses near 20 per thousand words, most of them not citations.

Citations near 7 per thousand words, sitting inside clauses.

Relative pronouns near 12 per thousand words, with at least one sentence where clauses stack between subject and verb.

Bare numerals for small numbers.

At least one semicolon enumeration per three paragraphs.

At least one "may" or "likely".

At least one Part 3.3 move, fitted to the argument.

Topic sentences read in sequence form the argument alone.

No phrase exists to sound sophisticated.

## 9.3 What not to claim

Do not report a detector score as evidence a draft succeeded. Do not imply the output will read as human-written. Report what was measured and what remains unverified.

# Part 10. Maintenance

When Rich rewrites a draft or corrects a phrasing, treat it as evidence this file is missing something, and offer in one line to record it here. Do not treat a factual correction, or a choice he flags as specific to the document at hand, as a change to the standard.

Two generated copies of the standard exist: the `my-writing-style` skill and each project's `.github/copilot-instructions.md`. Both are made from `_AgentKit/academic-writing-style.md` and hold nothing of their own. When that file changes, run `install_skills.sh --apply` and upload the skill to claude.ai, or the `grant-proposal-writing` skill will point a drafting session at a stale base standard.

The `grant-proposal-writing` skill cites part numbers from this file, so add parts at the end rather than renumbering existing ones.

Source for Part 5, Part 6, and Part 7: Wikipedia:Signs of AI writing, https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing

# Part 11. Structure by document type

For a manuscript, keep a clear distinction among what was done, what was observed, what can be inferred, and what remains uncertain.

For summarizing a statistical result:

1. Identify the association, relationship, or comparison being described.
2. Report the numerical point estimate and interpret it.
3. Describe the uncertainty or precision (standard error, confidence interval, p-value).
4. Report the interpretation of that uncertainty.

For grants, see the `grant-proposal-writing` skill.

# Part 12. Hedging and uncertainty

Hedge where the evidence requires it. Do not hedge an obvious point.

Prefer:

- "These findings suggest..."
- "This pattern is consistent with..."
- "This design supports estimation of..."
- "This analysis does not by itself establish..."
- "The interpretation depends on..."
- "A plausible explanation is..."

Avoid:

- "This proves..."
- "Clearly..."
- "Undoubtedly..."
- "The results demonstrate..." unless the design supports that claim.

# Part 13. Common preferred phrasing

Prefer:

- "This distinction matters because..."
- "The central problem is..."
- "This approach separates..."
- "This design allows us to estimate..."
- "The analysis will evaluate..."
- "The interpretation requires..."
- "We will use..."
- "We will test..."
- "We will estimate..."

Avoid:

- "The literature has long recognized..."
- "A growing body of literature..."

# Part 14. Before and after examples

## Example 1: Vague methodological prose

Before:

We will use advanced statistical methods to harmonize measures across studies and improve validity.

After:

We will use item response theory and confirmatory factor analysis to evaluate whether cognitive test items measure the same construct across studies. These models will identify items that function differently across groups and estimate cognitive scores that account for item-level differences when the model assumptions are supported.

## Example 2: Weak interpretation of null results

Before:

There was no difference between groups, showing that the two assessments are equivalent.

After:

We did not observe a statistically significant mean difference between groups. This result does not establish equivalence. Evidence for interchangeability requires attention to the confidence interval, the minimum meaningful difference, agreement between individual scores, and whether reliability is adequate for the intended use.

## Example 3: Causal overstatement

Before:

Delirium causes long-term dementia and mortality.

After:

Post-operative delirium is associated with later dementia and mortality. Estimating whether this association reflects a causal effect requires careful attention to pre-operative cognitive status, comorbidity, selection into surgery, survival, and other sources of confounding and selection bias.

# Part 15. Outlining

When Rich says the task is outlining, return an outline. He writes the prose himself. The outline carries the argument and the evidence without handing him phrasing, because phrasing he reads is phrasing he absorbs.

## 15.1 Review first

The materials, the results, his instructions, and the conversation in this chat. Treat the chat as source material, not as scaffolding to discard.

## 15.2 Form

Bulleted lists, nested to show subordination.

SEE per section: the claim, why it matters, the evidence or example.

Fragments only. Noun phrases, verb stems, symbols. Never a sentence he could paste.

Fewest words that carry the point. Cut articles, copulas, and connectives wherever meaning survives.

No topic sentences, no transitions, no closing lines. Those are his to write.

## 15.3 Carry these whatever the word budget

Citations at the point of use, author and year.

Numbers verbatim. Point estimates, intervals, sample sizes, degrees of freedom. Do not round, convert, or restate.

Gaps. Mark where evidence is missing, a claim is unsupported, or an inference outruns the design.

Provenance. For each item, whether it came from the materials, the results, his instructions, the chat, or inference.

## 15.4 Carve-outs from the base standard

These override the base rules for outlines only.

Part 3.4 and Part 5.13 formatting. Bullets and nesting are required here. Prose-instead-of-bullets is the drafting default, not the outlining one.

Part 2.2 on preferring more words to a vague image, and on mechanism getting the words it needs. Compression wins. Where a mechanism will not survive compression, name it in a fragment and mark it for expansion rather than explaining it.

Parts 3.5 and 3.6, and the Part 9.2 check that tests them. Sentence-length and density targets do not apply, because there are no sentences. Part 9.1 still applies.

Parts 12 and 13, the hedging and phrasing banks. Do not draw on them. Supplying a finished phrase is the failure this part exists to prevent.

Part 1 still applies in full. So does Part 5, wherever a fragment can violate it.

## 15.5 Failure modes

Do not polish. Do not return a paragraph alongside the outline for reference.

Do not offer to draft the prose unless he asks.

Where a point will not reduce to a fragment without losing the claim, say so in one line and leave the fragment.
