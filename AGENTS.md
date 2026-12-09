# AGENTS.md

Guidance for coding agents working in this repository.

## What this is

A Typst package (`basic-resume`, see `typst.toml`) that provides an ATS-friendly resume template. The minimum supported compiler is Typst 0.13.0 (`compiler` in typst.toml). Code must also compile warning-free on the latest Typst.

## Fork lineage

This repo (`origin` = Lxxrs/basic-typst-resume-template) started as a fork and now develops on its own. Its sources stay as remotes, and a change from them gets ported by hand when it's wanted:

- **`upstream` = [stuxf/basic-typst-resume-template](https://github.com/stuxf/basic-typst-resume-template).** Merged in up to 2026-11-27; anything later gets ported, not merged.
- **`fork` = [joelfischerr/basic-typst-resume-template](https://github.com/joelfischerr/basic-typst-resume-template).** Taken: the auto-formatter pass, the en dash for date ranges, `profile-image` and `nationality` (from its vertical header, which was later removed), the spaced en dash. Not taken: "Prepare for standalone package", "Update to v0.2.11".
- **Unmerged upstream PRs.** Taken: #40 (en dash, through joelfischerr's commits), #46 (`link-color`; it defaults to `""`, which falls back to `accent-color`, where #46 defaults to blue), #45 (contact fields and username shortcuts, rebuilt without `scienceicons`; not taken: its `gitea` field, which duplicated `forgejo`).

These Taken / Not taken lists are the record of what the repo already contains: a ported change gets a new commit ID, so git alone can't tell. To port anything, use the `sync-upstream` skill (`skills/sync-upstream/`).

The code is organized for this repo, not to match upstream's files. What stays compatible is the public interface: basic-resume's function and parameter names, so a document written for it keeps working here. Add names freely; renaming or removing one is a breaking change (`feat!:`).

A port keeps this repo's deliberate differences: `justify: false` (upstream justifies), a starter template that shows the profile photo, a single horizontal header (joelfischerr's vertical header was dropped on purpose), and contact icons only from `src/assets/icons/` (upstream's `src/assets/orcid.svg`, from v0.2.10, was dropped).

## Commands

`just --list` shows every recipe with a one-line description. Requirements: `just`, `typst`, Tytanic (`tt`) 0.4.1, `prek`, `cargo` (prek builds the pinned typstyle with it), Python 3.11+, poppler (`pdftotext`), uv (`uvx` runs pdfminer for `just ats`). Things the recipe list doesn't say:

- `just test contact/icons` runs one test, named by its folder under `tests/`. `just test -e 'r:^contact/'` runs a group.
- `just update [name]` regenerates reference PNGs. Run it only for layout changes you've confirmed are intended.
- `just check` fails on any compiler warning. `TYPST=/path/to/typst` selects the compiler.
- Install with `just install` and import `@local/basic-resume:<ver>`. `just install-preview` overwrites the official `@preview/basic-resume` of the same version for every local project.
- typstyle is pinned through `rev` in `prek.toml` (`typstyle-rs/pre-commit-typstyle`, whose tags match typstyle versions) and runs at 120 columns, Tinymist's default width. Keep it on the latest release with `just update-hooks`.
- `just publish` is upstream's release script and submits from stuxf's registry fork. Publishing waits until this fork has its own package name.

## Agent skills

`skills-lock.json` records every skill. `npx skills install` installs them into `.agents/skills/` and links them into `.claude/skills/`. Both folders are gitignored, so run it after cloning. This repo's own skills live in `skills/<name>/`, which is the source the lockfile points to. Edit them there, then run `just update-skill <name>` so the installed copy and the lockfile pick up the change.

## Architecture

Where things go:

- `src/` is the package: its Typst modules, the words it prints (`src/lang/`), and the contact icons (`src/assets/icons/`, SVG files from Font Awesome Free, and dblp from Simple Icons, drawn in the link color). The package has no external dependencies; keep it that way.
- `template/` is the starter that `typst init` copies. `main.typ` holds the personal details and settings, then includes one file per section from `sections/`. Its sample images are in `assets/`. The sample is written in every language of `src/lang/` at once, with `tr()` for the text that differs, so a change to the sample needs its text in each language. `package.typ` holds the template's one import of `@preview/basic-resume:<version>` (not a relative path), which the other files import. `scripts/check` fails if any import of the package in `template/` names another version than typst.toml, and compiles the template in every language.
- `tests/` holds the Tytanic tests, in one folder per module they cover, and the ATS snapshots (`tests/ats/`).
- `scripts/` holds the packaging and the checks that the `just` recipes run. `scripts/packaged.py` holds the steps that `check`, `ats` and `assets` share: building the package, initializing its template in every language, and the compile flags.

The modules of `src/`, one concern each:

- `lib.typ` is the public interface: it re-exports every name a resume can use from the module that holds it, and nothing else. **A new public function must be added to its imports**, or package users can't see it.
- `resume.typ` holds `resume(...)`, the `#show: resume.with(...)` template. It sets page and text, styles `==` headings (small caps + rule), and builds the header: the name as the level-1 heading, an optional job title, the contact line, and an optional circular photo, which `photo-beside` sizes via `measure()` to the header's height.
- `contact.typ` builds the contact line. `contact-fields` lists every field in the order the header shows them, with the kind of value each takes: a kind turns the value into the text shown, its link, and the name of the service for a label. `contact-link` renders one field, `contact-line` the whole line. Icons leave gaps that make pdftotext split a line (at about 1em), so `contact-icon` bridges each one with an invisible "|"; keep that budget in mind when changing icon sizes or spacing. A new contact field needs a parameter of `resume()`, passed on in its `contact-line` call; an entry in `contact-fields`; its icon as `src/assets/icons/<field>.svg`; the icon's alt text under `[icons]` in every `src/lang/*.toml`; a row in the README's Contact Fields table; and a case in `tests/contact/inputs`.
- `entries.typ` holds the section entries (`edu`, `degree`, `work`, `role`, `project`, `certificates`, `extracurriculars`) and the `generic-two-by-two` / `generic-one-by-two` layouts they build on.
- `links.typ` turns web addresses into links: `web-url` adds `https://` unless the value has a scheme, and `web-text` shows an address without it. Contact fields and the URLs of projects and certificates use them.
- `dates.typ` holds `dates-helper`, which joins dates with `sym.dash.en` plus spaces. Text ligatures are disabled for ATS parsing, so `--` would not become a dash, and a math `$dash.en$` would need alt text under PDF/UA. If `start-date` is omitted, it shows only `end-date`. Dates in `"YYYY-MM"`, `datetime` or `"present"` form are translated; any other string comes back unchanged, as a string, and content, such as a date written with `tr`, stays as given (`tests/dates` checks both).
- `i18n.typ` loads the words the package prints itself from `src/lang/<code>.toml`: months, "present", the GPA label, `section(key)` headings, and the photo's and icons' alt text. A language falls back to `en.toml` word by word, and a key `en.toml` lacks fails the build. Code reads the language from `text.lang` in `context`, or from `resume`'s `lang` in the header. A new word the package prints goes into every `src/lang/*.toml`, never into code. It also defines `tr(en: …, de: …)`, which picks the user's own text for the resume's language (else English, else the first given), and `section(en: …, de: …)` for any other heading. A heading of `== #tr(…)` fails PDF/UA, because its title only exists in context, so `section` wraps the whole heading in `context`.

Every optional parameter takes an empty string `""` for "omit", not `none` (except `profile-image`).

## Tests (Tytanic)

- A test is a folder with a `test.typ`, in the folder of the module it covers: `tests/contact/icons/` tests `src/contact.typ`. `tests/sample/` renders the full two-page resume.
- Tests import by root-relative path: `/src/lib.typ` for the public interface, or a module such as `/src/contact.typ` to check its internals.
- Directories with `ref/1.png` are visual-regression tests compared at 144 ppi, max-delta 1, zero deviations. Directories without `ref/` are compile-only.
- The photo tests read the template's placeholder photo, `template/assets/profile.svg`. It ships with the package template on purpose.
- Reference PNGs must come from Tytanic 0.4.1 (`just update`). PNGs exported by other tools (e.g. an editor preview) differ in anti-aliasing and fail at max-delta 1.
- `tests/ats/` holds the ATS snapshots: the text `pdftotext` extracts from the packaged template (`template`, plus `template-<lang>` for every other language in `src/lang/`) and from every visual test, in reading order (`<name>.raw.txt`) and with `-layout` (`<name>.layout.txt`), the text pdfminer extracts (`<name>.pdfminer.txt`, a second extractor that groups text differently), plus the link targets from `pdfinfo -url` (`<name>.links.txt`), which hold the full addresses where the visible text drops `https://` or shows only a username. A visual test's snapshots are named by its path (`tests/ats/contact/icons.raw.txt`). `just ats` compares them. A diff means the text an ATS reads changed. Run `just ats-update` only for intended changes, and read the diff for reordered or garbled text. A new visual test needs `just ats-update` once. It compiles every PDF as PDF/UA-1 (`--pdf-standard ua-1`), so an image or equation without alt text fails it. The same run fails on private-use, unassigned or ligature characters in the text, on fonts that `pdffonts` reports as not embedded or without a Unicode map, and when the template's text with contact icons differs from its text with `contact-icons: false`, apart from line breaks.
- CI (`.github/workflows/tests.yml`) runs `scripts/check` on Typst 0.13.0 and the latest Typst, and runs Tytanic 0.4.1, which embeds Typst 0.15.1. Reference images are tied to that renderer.
- `.github/workflows/ats.yml` runs `scripts/ats` with Typst 0.15.1 and Ubuntu's poppler. The snapshots collapse runs of spaces, so poppler versions that pad columns differently still match.

## Releasing

Packaging (`scripts/package`) copies the working tree minus typst.toml's `exclude` list, including uncommitted files, and aborts on symlinks. That's why the agent and editor tooling (`.agents/`, `.claude/`, `.vscode/`, `AGENTS.md`, `CLAUDE.md`, …) and the hook and changelog configs are in `exclude`. Add every new dev-only file there too. The package contains exactly: typst.toml, README, LICENSE, CHANGELOG, thumbnail, `src/`, `template/`. An in-tree output dir must be excluded (use `out`).

On a version bump, update all of these together: `typst.toml` `version`, the import in `template/package.typ`, the README version line and Quick Start import, and a CHANGELOG.md `## [v<version>]` section. Then run `just assets`, so the thumbnail and README examples show the released template. Between releases, `assets.yml` re-renders them after every push to main that touches `src/`, `template/` or typst.toml, and collects the results in one open PR (`chore/refresh-example-assets`). Merge that PR instead of running `just assets` when it's open. Don't commit re-rendered assets in feature branches. Pushing a `v*` tag runs `release.yml`, which checks that the tag matches typst.toml.

git-cliff generates CHANGELOG.md from the commit messages (see "Commit messages"). `.cliffignore` lists older upstream commits that git-cliff must skip. The hand-written `[Unreleased]` notes predate this and get folded into the first generated release. The fork will publish under its own name later. Until then, the package name and version stay as they are.

## Commit messages

Commits follow Conventional Commits. The prek commit-msg hook checks only the format, so choose the type yourself: before every commit, walk this list against the diff and take the first match.

1. `fix`: corrects broken behaviour anywhere, in the package or in the tooling (a script, workflow or hook that misbehaved). Broken means `fix`, whichever folder it's in.
2. `feat`: a new capability for package users (a parameter, function or layout).
3. `refactor`, `perf`, `style`: package code changes that keep the output the same.
4. `test`: tests and reference images only.
5. `docs`: README, AGENTS.md, skills, code comments, re-rendered example assets.
6. `build`: packaging and release machinery (`scripts/`, typst.toml, Justfile, hook and tool pins).
7. `ci`: `.github/workflows/`.
8. `chore`: maintenance nothing above covers (editor and git config).

Mark a breaking change to the package API with `!` (`feat!:`). Scope tooling changes with the tool's name (`fix(assets):`), so package users can tell them apart in the changelog. A commit that needs two types is two commits.

The type decides where package users read about the change. git-cliff gives feat, fix, docs, refactor, perf, style and test their own changelog sections and collects build, ci and chore under Miscellaneous Tasks.

## External docs

Fetch these when you need a tool's details:

- Typst language and standard library: <https://typst.app/docs/>
- Typst Universe package rules (name, manifest, template): <https://github.com/typst/packages/blob/main/docs/README.md>
- Tytanic (tests, `tt`): <https://typst-community.github.io/tytanic/>
- typstyle: <https://typstyle-rs.github.io/typstyle/>
- git-cliff: <https://git-cliff.org/docs/>
- just: <https://just.systems/man/en/>
- prek: <https://prek.j178.dev/llms.txt> (an index of its docs, written for agents)

## Local notes

`docs/codebase/` is uncommitted and may be missing. When it's present, read it before larger changes. It contains STACK, STRUCTURE, ARCHITECTURE, CONVENTIONS, INTEGRATIONS, TESTING, and CONCERNS (known breakages and open questions).
