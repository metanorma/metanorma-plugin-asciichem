# Changelog

All notable changes to this project will be documented in this file.

## [0.1.15] - 2027-01-03

### Changed
- moxml runtime requirement widened from `~> 0.6.84` to
  `>= 0.6.84, < 0.8`, allowing moxml 0.7.x (and lutaml 0.12.90) now
  while remaining resolvable with metanorma 3.6.30 on moxml 0.6.x.
- CI and release jobs default to Ruby 4.1; the matrix still tests
  3.3, 3.4, 4.0, 4.1 and ruby-head.

## [0.1.14] - 2026-12-29

### Added
- A `ruby-head` canary CI leg (informational, `continue-on-error`); the
  leg source-builds the native gems for the running Ruby (parsanol's
  prebuilt extension does not load on the dev build — parsanol-ruby#775).

### Changed
- Dependency floors raised to the latest releases: asciichem
  `>= 1.2.20.20`, moxml `~> 0.6.84`; dev: metanorma `~> 3.6`, rake
  `~> 13.4`, rubocop `~> 1.93`.

## [0.1.13] - 2026-12-26

### Changed
- Ruby 4.0 and 4.1 CI legs are required: both pass on 4.1.0 final with
  metanorma 3.6.16 (the `Ractor.main?` fix) and lutaml 0.12.48.

## [0.1.12] - 2026-12-26

### Changed
- Ruby 4.0 and 4.1 join the CI matrix as informational legs (#27, #28);
  both pass on 4.1.0 final. The suite supplies `Ractor.main?` on Ruby 3.3
  for the metanorma 3.6.15 load (metanorma/metanorma#2032; drop it once the
  metanorma floor is >= 3.6.16).

## [0.1.11] - 2026-12-18

### Changed
- asciichem floor raised to `~> 1.2`, `>= 1.2.20.6`, moxml floor to
  `~> 0.6.57`.

## [0.1.10] - 2026-12-17

### Changed
- moxml floor raised to `~> 0.6.55` (the 0.6 series removed the Opal
  surface — lutaml/moxml#516).

## [0.1.9] - 2026-11-15

### Changed
- asciichem floor moved to the 1.x line (`~> 1.1`, `>= 1.1.0`): the
  gem renumbered onto the {engine semver}.{runtime increment} scheme
  (1.1.0.1 current), so the 0.31 pin could no longer resolve the
  ecosystem's current line. The suite's fetcher stubs mirror the
  current `AsciiChem::Resolver::Adapter#get` signature
  (url, headers, limit).

## [0.1.8] - 2026-11-11

### Changed
- asciichem floor consumed at 0.31.12 (the citation `sources:`
  allow-list). All shipped sources — PubChem, OPSIN, CAS Common
  Chemistry — now resolve by default (maintainer decision:
  CC BY-NC 4.0 acceptable on by default; attribution rides every
  record and bibitem).

### Added
- The `asciichem-sources` document attribute: a comma-separated
  allow-list limiting what the document's `@cite` annotations may
  resolve against (e.g. `:asciichem-sources: pubchem,opsin` keeps a
  document NC-free). Cited sources outside the list are skipped with
  a warning — no bibitem, build stays green.
- Prose framed for the Metanorma plugin contract (the host is
  Metanorma; extension registration is the host's).

## [0.1.7] - 2026-11-10

### Changed
- asciichem gem floor consumed at 0.31.11: `@cite` dataset bibitems
  now carry the resolver provenance as a note (retrieval source,
  version, and the source's required attribution — CAS Common
  Chemistry results carry the CC BY-NC 4.0 terms into the rendered
  document).

## [0.1.6] - 2026-11-05

### Changed
- moxml pinned to the 0.6 line from 0.6.1 (the follow-up to the 0.6
  forward-pin: resolves to 0.6.2; suite green against it).

## [0.1.4] - 2026-10-21

### Added
- Pilot document: `examples/pilot/aspirin.adoc` — aspirin end to end
  through standoc (a `[chem]` block rendering as MathML plus an
  `@cite` dataset bibitem), compiled in CI.

### Changed
- README: pilot document section.

## [0.1.3] - 2026-10-19

### Changed

- `asciichem` floor raised to `~> 0.30`, `>= 0.30.1` (moxml-based XML layer, CML group round-trip fix) and validated: the plugin suite passes against asciichem 0.30.1 with moxml 0.5.146 (the release carrying the namespace-bound XPath fix, lutaml/moxml#398).

- Runtime dependencies slimmed: `asciidoctor` and `nokogiri` are
  gone. The host provides asciidoctor (metanorma-standoc requires
  and registers the gem); the one direct XML touchpoint (setting
  the InChIKey anchor on the emitted bibitem) now goes through
  `moxml` (`~> 0.5`), the same adapter layer the rest of the
  lutaml ecosystem uses.

## [0.1.1] - 2026-09-22

### Changed

- Dependency floors raised to the suite-validated versions,
  pessimistically: `asciichem ~> 0.29, >= 0.29.2`, `nokogiri
  ~> 1.18`; `asciidoctor` unchanged.

## [0.1.0] - 2026-09-22

First release, published under the final name and namespace (the
rename from the pre-release `asciichem/metanorma-asciichem` layout
happened before anything shipped, so it is invisible to users).

### Added

- `[chem]` block: AsciiChem source parses to the semantic model and
  renders as a MathML stem (`<formula><stem type="MathML">` in
  Metanorma semantic XML). Block ids and titles carry over; invalid
  sources log an error and keep the block as sourcecode.
- `chem:[]` inline macro (target and attribute forms) for inline
  chemistry, emitting the core-stem node shape so metanorma
  converters dispatch it correctly.
- Substance citations: `@cite`-annotated molecules in `[chem]` blocks
  resolve through `AsciiChem::Citation` to dataset-type Relaton
  bibitems, one per (source, substance), deduplicated, anchored by
  InChIKey, appended as a `[bibliography]` section.
- `:asciichem-cache-dir:` document attribute for offline,
  reproducible citation resolution.
- End-to-end metanorma-standoc compile spec (`standoc_spec.rb`);
  per the plugin contract the gem exposes extension classes and the
  host (metanorma-standoc) registers them, as it does for
  lutaml/glossarist.
- Citation anchors are derived from the emitted bibitem XML (works
  under both relaton-bib major lines) instead of vendor object APIs.
