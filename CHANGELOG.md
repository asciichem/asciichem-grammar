## 0.14.0 — 2027-01-01

- Polymers and biologics (asciichem-ruby#353): `polymer[Name](params){...}`
  with nested balanced-brace `block[Name](...){...}` bodies,
  `peptide[Name](params){residue sequence}`, and
  `nucleic[Name](params){base sequence}` are first-class beyond-formulas
  productions. Artifact + checksums ride.

## 0.13.0 — 2026-12-31

- Atom maps: the `@map(n)` atom annotation — the canonical AsciiChem
  spelling of SMILES bracket atoms' `:n` (`[C:1]` → `C@map(1)`) and
  the reaction atom-mapping number every runtime round-trips through
  the model and the wire form. `map_annotation` is the final
  `atom_annotation` alternative (digits only, inside `@map(...)`), so
  existing annotations are untouched and `C@map(1)` /
  `Fe^3+@map(12)` parse. Closes the grammar half of
  asciichem-ruby#348. Artifact + checksums ride.

## 0.12.0 — 2026-12-31

- The free electron `e^-` becomes a first-class species: `electron`
  parses `e^-` (optional charge superscript; bare `e` canonicalises)
  with an optional coefficient (`2e^-`), and reaction terms accept
  `electron / molecule`, so half-reactions parse as ordinary
  reactions. The electrochemical `cell` joins two `half_cell`s with
  the salt bridge `||`, each half-cell a `|`-separated species list
  (`Zn(s) | Zn^2+(aq) || Cu^2+(aq) | Cu(s)`). Closes
  asciichem-grammar#20. Artifact + checksums ride.

## 0.11.0 — 2026-11-23

- The molecule production takes mhchem's tight parenthesised phase —
  `(aq)` / `(l)` / `(s)` / `(g)` — between the units and the state
  mark. Collision-free by case (lowercase phases vs capitalised
  element symbols); a spaced phase rejects. Closes the phase-states
  half of asciichem-ruby#214. Artifact + checksums ride.

## 0.10.0 — 2026-11-23

- The donation arrows `<=>+` / `<=>-` join `arrow_kind` (alternating
  first; the decorated prefixes can no longer be consumed by `<=>`).
  Closes the mis-parse hazard and the donation-arrow parity gap
  tracked on asciichem-ruby#214. Artifact + checksums ride.

# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Changed
- **P1b — DSL-shaped captures (0.3.1)**: every structural rule
  (molecule, reaction, group, annotated_molecule, cascade segments,
  annotation items) is captured, so the artifact tree adapts to the
  exact shapes asciichem-ruby's shared TransformRules consume — the
  PARG engine passes the full asciichem-ruby suite (2024 examples)
  byte-identically to the reference parser. Closers are captured
  with keys and beyond-formula captures hold content only (no
  opening brackets), matching the DSL. The engine-side adapter
  unwraps the captured wrappers; unwrapping exists because captured
  sequences with embedded repetitions yield arrays and uncaptured
  sequence rules drop captures inside repetitions (both filed
  upstream to parsanol-ruby).

### Added

- **P1a — full grammar**: the complete AsciiChem syntax as PARG —
  beyond-formulas constructs (crystal, spectrum, calc, zmatrix,
  mechanism), electron configurations, atom annotations
  (coordinates/parity/multiplicity/title/fractional), Lewis markers,
  stereo prefixes, text and embedded-math runs, molecule annotations,
  and reaction cascades.
- **Corpus parity: 227/227** — every parse/reject fixture in the
  shared conformance corpus (asciichem-tests) behaves identically
  under the PARG artifact (`scripts/corpus-parity.rb`).
- CI: grammar acceptance (inline tests) + corpus parity on push/PR,
  against pinned parsanol-ruby and pubid-grammar refs (the selfhost
  artifact follows the upstream pubid-grammar convention).

### Fixed (during parity)

- braced sub/superscript values (`H_{2}O`, `Ca^{2+}`, `Fe^{(III)}`,
  `H_{}` — empty braces allowed); arrow conditions must ride the
  arrow with no gap; cascade segments fold into the reaction rule
  (parsanol is strict PEG — no repetition backtracking, unlike the
  parslet reference, so the cascade rule consumes segments greedily
  and correctly).
