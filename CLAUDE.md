# Claude Code Instructions

Project guidance for Claude Code (CLI, IDE, and the GitHub Action). The same conventions apply to GitHub Copilot --- see [`.github/copilot-instructions.md`](.github/copilot-instructions.md), which is the source of truth for style.

## Project context

`sds` holds the statistics prerequisites for the Morrison-Lab data science courses, as [Quarto](https://quarto.org/) fragments. It renders on its own as a website, and course sites can link to its pages by URL, so a page's path and its `#id` anchors are an interface: renaming either breaks those links. The scaffolding came from the UCD-SERG `qwt` template.

Authoritative style guide: [UCD-SERG Lab Manual](https://ucd-serg.github.io/lab-manual/) (source: <https://github.com/UCD-SERG/lab-manual>).

## Repository layout

- `index.qmd`, `chapters/`, `appendix-*.qmd` --- Quarto source pages
- `references.qmd` --- standalone reference page; excluded from the default website
  render (`!references.qmd` in `_quarto-website.yml`), so it isn't part of the
  normal site build
- `_quarto.yml`, `_quarto-website.yml` --- Quarto project + website config
- `sds` --- a self-referential symlink (`sds -> .`), so include paths written
  as `sds/...` (the paths a host site that keeps a copy of this repo at its root would use)
  also resolve when this repo renders standalone. This creates an unbounded
  `sds/sds/sds/...` path loop; `_quarto-website.yml`'s `!sds/` render
  exclusion keeps Quarto's own render-list glob from walking into it, but the
  symlink is not otherwise sandboxed --- avoid recursive/symlink-following
  operations (`find -L`, `rsync -a --copy-links`, unscoped `grep -r`) rooted
  at the repo root; scope such commands to real subdirectories instead.
  On Windows, Git can check the link out as a text file:
  "Building the site" in `README.md` has the fix.
  **lintr cannot be pointed away from it via `.lintr.R`'s `exclusions` field**:
  `lintr::normalize_exclusions()` always resolves exclusion paths with
  `normalize_path()`, which follows symlinks, so any exclusion naming `sds`
  (the directory, or a file under it) collapses onto the exact same absolute
  path as the real file it aliases and silently excludes that real file too.
  `lint-project.yaml` and `lint-changed-files.yaml` instead `rm -f sds` right
  after checkout, before invoking lintr, so its directory walk never sees the
  symlink at all.
- `_extensions/` --- vendored Quarto extensions.
  `_extensions/Morrison-Lab/qwx/` holds the lab's shared filters, from [`Morrison-Lab/qwx`](https://github.com/Morrison-Lab/qwx).
  Do not edit them here: fix them in qwx, and the weekly file sync (`.github/workflows/sync-site-scaffolding.yml`) brings the change here.
  The sync also updates this site's copy of each other extension in gha's [`quarto-extensions.csv`](https://github.com/Morrison-Lab/gha/blob/main/vendor-shared-files/bundles/quarto-extensions.csv), which the workflow does not name.
  The PDF format uses qwx's `breakable-code-figures.lua`, which [lets a figure that shows its code break across pages](https://github.com/Morrison-Lab/sds/issues/764).
- `latex-macros/` --- git submodule for shortcode/macro definitions (see `.gitmodules`)
- `R/`, `man/`, `DESCRIPTION`, `NAMESPACE` --- the project is also a small R package
- `references.bib` --- BibTeX bibliography
- `offwhite.scss`, `theme-picker.html` --- the website's Light / Off-white / Parchment / Dark theme dropdown
  (saved under `lds-theme`, falling back to `mln-theme`, shared with the slides and the other sites on this origin);
  `language-picker.html` --- the navbar dropdown that sets which R/Python tab is open in every `group="language"` tabset
  (copied from lds)
- `anchor-landing.html`, `anchor-index.py` --- vendored from [`Morrison-Lab/qwt`](https://github.com/Morrison-Lab/qwt) by `.github/workflows/sync-site-scaffolding.yml`; do not edit them here.
  `anchor-landing.html` keeps the reader's place while equations load, and sends a link to an id that moved to another page on to that page,
  using `_site/anchor-index.json`, which the `anchor-index.py` `post-render` step writes
- `styles.css` --- website styling; `styles-reveal.scss`, `qwt-reveal-toggle.html` (the same dropdown for slides), and the `revealjs-*.lua` filters drive the reveal.js slide output
- `assets/`, `images/` --- static image and asset files (site pages, docs, CI/PR screenshots)
- `.github/workflows/` --- CI workflow definitions
- `.github/scripts/` --- helper scripts used by workflows
- `.github/instructions/` --- path-scoped Copilot rules that attach by file glob (see `.github/copilot-instructions.md`)
- `CONTRIBUTING.md` --- contributor guide
- `_site/`, `_freeze/`, `.quarto/` --- build artifacts (do not edit by hand)

## Style conventions

Mirrors [`.github/copilot-instructions.md`](.github/copilot-instructions.md). Key points:

- **Semantic line breaks**: write one sentence per source line,
  and break a long sentence at a clause boundary,
  in every `.qmd` and `.md` file (Ezra, 2026-10-16: every Morrison-Lab repository uses them).
  `check-new-line-breaks.yml` blocks a PR that adds a packed line.
- **Lists of 3+ items**: use bullet lists rather than comma-separated prose. Always leave a blank line before a markdown bullet list (especially in `.qmd` files).
- **Code chunks**: HTML output folds code by default: `_quarto-website.yml` sets `code-fold: true` (with `code-tools: true`, so readers can show all code at once), as rme does. Keep the default when the *output* (plot, table) is the point and the code is incidental. Set `#| code-fold: false` on tutorial code, short examples, code that is the main focus, and chunks where the console output is the main content.
- **Visible results**: every code chunk readers can see should produce a visible result (figure, table, or console output); end assignment-only chunks with an expression that shows what they made. See "Every visible chunk shows a result" in `.github/copilot-instructions.md`.
- **R style**: respect `.lintr.R`. Run `lintr::lint_dir()` before declaring R changes done.
- **No nested calls in R**: `lint-changed-lines.yaml` lints the R code and R chunks that a PR adds or edits,
  with `lms::default_linters(nested_calls = TRUE)`.
  Its `nested_calls = TRUE` setting enforces the lab's [no-nested-calls rule](https://github.com/Morrison-Lab/ai-config/blob/main/shared/coding/avoid-nesting.md).
  The linters also flag base R functions that have tidyverse replacements.
  Run the same linters on a file before pushing with `lintr::lint("file.qmd", linters = lms::default_linters(nested_calls = TRUE))`.
- **Object names**: [name a code object after the term the prose uses](https://morrison-lab.github.io/psc/chapters/coding-style.html#sec-object-naming),
  such as `design_vector`, not after its symbol.
  gha's `check-language-suffix-names` fails a PR that adds a name built from `phi`,
  since the feature map has printed as D since October 2026.
  Where phi is still the symbol, put `# check-language-suffix-names: allow: <reason>` on the line before.
- **Math notation**: use semantic macros (`\coef{x}`, `\intcoef`, ...), index coefficients by their variable ($\beta_x$, not $\beta_1$), write inner products as dot products (`\dprod`) rather than transpose products, and derive a chain rule's inner derivative in its own aligned block. See "Math Notation" in `.github/copilot-instructions.md`.
- **Definitions and results**: a prose statement plus a display equation inside the same div, built from terms already defined, compact and general; regression models by their conditional distribution given the covariates, followed by examples from most general to most specific and a remark for any commentary. One term per `#def-` div, aliases in the same div, and a second new term in its own div ([Writing for teaching](https://morrison-lab.github.io/psw/chapters/teaching.html)). See "Definitions and results" in `.github/copilot-instructions.md`.
- **Derivations**: present them as exercise -> solution -> theorem -> proof, one exercise per step,
  with a proof that stands alone and may also cite the exercises.
  Give one operation per displayed line, each with its own justification,
  and never "cancel" as one step
  (removing parentheses, reordering, grouping, $a - a = 0$ and $a + 0 = a$ each get a line).
  Start from the side that simplifies rather than adding and subtracting a term.
  Give one result per theorem div (a semicolon joining two results is a sign to split).
  See "Derivations" in `.github/copilot-instructions.md`.
- **Attributions**: credit sources where readers can see them.
  Never credit the group's own sites or works, such as rme, lds, pds, the lab manual, papers and packages.
  Carry what those credit, and credit outside co-authors by name.
  Remove existing credits to the group's own work.
  Keep ordinary and publisher-required citation of the group's published papers and software.
  Keep links to the group's sites for further reading.
  The group is the maintainer and the lab's members (maintainer directives, 2026-10-05 and 2026-10-16).
  A credit that is only a citation goes inside the item's div as a final "Source: @key [locator]." line.
  Substantial prose about the source or history goes in a `rem-source-` remark div titled "Source: ..." right after the item's div and its proof.
  Never put a credit only in an HTML comment (maintainer directive, 2026-10-15).
  See "Attributions are reader-visible" in `.github/copilot-instructions.md`.
- **Useful resources**: a resource such as a course, book or video that covers a topic sds teaches goes in the Further reading section of the matching page,
  even when lds or another Morrison-Lab site already lists it
  (maintainer directive, 2026-10-15, answering a review question on Morrison-Lab/lds#841, a private repository the link checker cannot reach).
  If no page matches, add the resource to the Further reading section of the closest related page.
  If the page chosen has no Further reading section, add one headed `## Further reading`.
  Always link the resource.
  Adapt its material only where its license allows,
  and only when its terms (NonCommercial, ShareAlike) are compatible with this repository's license.
  Where they conflict, link and do not adapt.
  Credit adapted material as the Attributions bullet above says.
  See [`track-useful-resources`](https://github.com/Morrison-Lab/ai-config/blob/main/shared/workflow/track-useful-resources.md),
  and "Useful resources go in every repo that covers their topic" in `.github/copilot-instructions.md`.
- **Quarto chunks**: prefer chunk options as YAML-style `#|` directives, not as inline `r, opt = val` arguments.

## Working in this repo

- **Don't edit generated files**: `README.md` is built from `README.Rmd`; `_site/` and `_freeze/` are build outputs.
- **Local preview**: `quarto preview` (live reload). Full build: `quarto render`. When verifying a single edited page, render just that page (`quarto render <file>.qmd --to html`) rather than the whole site --- the `/render` command is for the full build.
- **Submodules**: `latex-macros/` is the only git submodule (see `.gitmodules`). Run `git submodule update --init --recursive` after cloning.
- **Spell check**: words go in `inst/WORDLIST` (see `.github/workflows/check-spelling.yaml`). Update the wordlist instead of disabling the check.
  That check reads only `DESCRIPTION`, `man/`, `vignettes/`, and the Markdown files at the root.
  `check-typos.yml` covers the pages: it flags known misspellings on the lines a pull request adds.
  A word that it misreads goes in `_typos.toml`.
- **Link check**: tuned in `lychee.toml`; prefer fixing broken links over adding exceptions.
- **Other CI checks**: workflows also verify bibliography DOIs (`check-bibliography-dois.yml`) and flag non-standard characters (`check-non-standard-chars.yaml`). Fix the flagged source rather than relaxing the check.
- **Running the CI checks locally**: before each push, run every gha content check this repository's workflows call, with their own settings, in one command (about 30 seconds):

  ```bash
  python3 ../gha/content-checks/run-caller-checks.py --input "terms-dirs=../mds ../pds" --input "phrases-dirs=../lads ../vcods"
  ```

  It needs a clone of [`Morrison-Lab/gha`](https://github.com/Morrison-Lab/gha) beside this one (pull it first),
  and this repository's submodule checked out (`git submodule update --init latex-macros`).
  For `check-term-links` it also needs clones of `mds`, `pds`, `lads`, and `vcods` beside this one,
  the four sites CI reads.
  `mds` and `pds` supply the terms,
  and `lads` and `vcods` supply the phrases.
  Leave the `latex-macros` submodule of those four empty, as CI does:
  with it checked out, the local run can report an ordinary word, such as "list", that CI passes (sds#849).
  It checks the merge of `origin/main` and your branch, uncommitted changes included.
  Stage a new file to include it.
  At the end it lists the checks that run only in CI, such as `check-links`.
- **Wiktionary before the first push**: look up the title of a new `#def-` div in [Wiktionary](https://en.wiktionary.org/).
  CI's `check-def-wiktionary` warns when the word has an entry that the definition does not cite,
  and that warning fails the annotation gate.
  When the entry has only another meaning, put `<!-- wiktionary-link: wrong-sense: <name> -->` inside the div.
- **Cross-page references**: cite an id on any page of sds as `@id` or `[text](#id)`, without its page,
  so that a div can move to another page without a change to the text that cites it.
  `cross-page-refs.lua` in the qwx extension turns each one into a link to the page that holds the id,
  and gha's `check-page-prefixed-links` refuses `[text](page.qmd#id)` in a new line.
  An `@id` inside a formula, such as `\text{(@thm-mle-use-log)}`, becomes a link too (`math-xrefs.lua`).
  Cite an id on another lab site as `[text](@pds:def-variance)`.
  A misspelled id in `[text](#id)` stays as written with no warning,
  and a misspelled `@id` prints as `?@id`,
  so follow each new link in the rendered page.
- **Term links**: `check-term-links.yml` judges every line a PR edits, including words that were already there.
  Wrapping old words in a link on sds#661 (2026-11-29) failed it on the verb "maps",
  which mcs defines as an alias of "function".
  So run the CI checks locally (the previous item) before the first push of any line edit.
  When the flagged word is not the defined term, such as a verb, add `<!-- check-term-links: allow: <reason> -->` to the line rather than deleting the word.
- **Re-running the Claude review**: a `/review` comment starts no review here, because no workflow answers one (sds#655).
  Run the `claude-code-review.yml` workflow on `main` with the PR number (`workflow_dispatch` input `pr_number`).
  A push to the PR's branch also starts a review.
- **Dependencies**: Dependabot auto-updates the `latex-macros` submodule and GitHub Actions (see `.github/dependabot.yml`); don't bump those by hand unless a PR needs it.

## Pull request expectations

- Keep PRs scoped --- bug fixes shouldn't smuggle in refactors.
- Write commit messages and PR descriptions explaining the *why*, not just the *what*.
- Don't bypass CI failures (spell check, link check, lint, bibliography DOIs, non-standard chars) --- fix the underlying issue.
- Don't commit `_site/` or `_freeze/` changes unless that is genuinely the intent of the PR.

## Shared lab rules

The lab's cross-repository rules live in [`Morrison-Lab/ai-config`](https://github.com/Morrison-Lab/ai-config),
which `.claude/settings.json` enables as the `ai-config@Morrison-Lab` plugin.
Enabling is not installing: a local session needs `claude plugin install ai-config@Morrison-Lab` once.
When the plugin is not loaded (for example, in a session rooted above this checkout),
read the rules from a clone of ai-config before content work, in particular:

- `shared/writing/` --- definitions, derivation steps, fact-checking, cross-references, plain prose
- `shared/coding/` --- R style, ASCII punctuation in source
- `skills/quarto-authoring/references/divs-and-spans.md` --- no theorem-type div nested inside another

## Where sds sits among the lab's sites

The lab's course sites form a prerequisite sequence
(canonical copy: `shared/writing/course-sequence.md` in [`Morrison-Lab/ai-config`](https://github.com/Morrison-Lab/ai-config), added by [Morrison-Lab/ai-config#4277](https://github.com/Morrison-Lab/ai-config/pull/4277)):

```
mcs -> mds -> lads -> vcods -> pds -> sds -+-> lds  (prediction-focused statistics)
                                           +-> rme  (model-inference-focused statistics) <-- win, cie (causal inference)
```

- sds is the shared trunk for lds and rme:
  material both branches need belongs here, not duplicated in either.
- sds may rely on mcs, mds, lads, vcods, and pds for content.
- Linear algebra lives in [lads](https://morrison-lab.github.io/lads/),
  and vector calculus and optimization in [vcods](https://morrison-lab.github.io/vcods/);
  link to those pages, not to the mds pages they moved from (Morrison-Lab/mds#1008).
- The shared math basics (logic and proof writing, sets, functions, number systems, relations, induction, growth rates, expressions and algorithms, notation) live in [mcs](https://morrison-lab.github.io/mcs/);
  link to the mcs page, not to the mds stub that redirects there (Morrison-Lab/mcs#60).
- sds may link to lds, rme, win or cie only as further reading on advanced topics,
  never to define or explain something an sds page needs.
  The exception is the pages that [sds#710](https://github.com/Morrison-Lab/sds/issues/710) is moving to lds
  (prediction, model validation and classification):
  until each move finishes, those pages link to the lds definitions that replaced their copies,
  as Ezra chose on 2026-12-13 ("Merge into lds pages").
  A lab exercise's Hint may also link the lds programming primer for the code it needs,
  since every lab hint links the primer and sds has none of its own
  (Ezra, 2026-12-22, on [sds#763](https://github.com/Morrison-Lab/sds/pull/763)).
  repo-only: he answered "Keep the lab hints' links to the lds programming primer in sds?"
  with "Keep primer links, note exception".

## Relationship to rme

This repository is the canonical home for the statistics prerequisites
that [`Morrison-Lab/rme`](https://github.com/Morrison-Lab/rme) carries as appendices
(`estimation.qmd`, `inference.qmd`, `intro-MLEs.qmd`, `bayesian-inference.qmd`, `basic-statistical-methods.qmd`, `exploratory-descriptive.qmd` and `nonparametric-models.qmd`).
rme will drop those appendices and point readers here
([rme#1204](https://github.com/Morrison-Lab/rme/issues/1204)).

- rme is a good first place to look for content, not an authority on content or style:
  much of it predates the lab's style rules.
  Check what you port, fix what is wrong, and bring it up to the current rules.
- Keep rme's `#id`s, so rme's links can be repointed by changing only the path.
- Don't outsource content to rme (see the sequence above):
  define and explain core material here, or rely on mds/pds,
  so rme can point to sds rather than the reverse.

## Things to avoid

- Reformatting unrelated files.
- Inventing URLs or citations --- only use sources actually present in `references.bib` or explicitly provided.

<!-- ai-config:begin (managed by Morrison-Lab/ai-config scripts/wire-repo-config.py) -->
## Cross-project agent rules (ai-config)

This repository follows the maintainer's cross-project agent rules in
[Morrison-Lab/ai-config](https://github.com/Morrison-Lab/ai-config).
If your harness has not already loaded them (Claude Code loads them through
the ai-config plugin), read
[AGENTS.md](https://github.com/Morrison-Lab/ai-config/blob/main/AGENTS.md)
before starting work, and follow it alongside this file.
This file's own instructions add to those rules, and win only where they are
more specific.
<!-- ai-config:end -->
