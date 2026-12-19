# AGENTS.md

Guidance for contributors and coding agents working on `zebra-mark`.

## Project Overview

`zebra-mark` is a writing revision package for Typst providing inline and anchored notes, track changes, four output modes (`draft`/`diff`/`revised`/`final`), a `page.foreground` margin overlay, and structured `<zebra-mark>` metadata.

- Entry point: `lib.typ` (public API exports only).
- Core modules in `src/`:
  - `state.typ` — config state, built-in palette, monospace font stack, vector icon, and `en`/`zh` i18n dictionaries.
  - `core.typ` — config resolution, validation helpers, i18n, filtering, `query`-based numbering, inline badges, `zebra-suppress`, and metadata emission.
  - `notes.typ` — `zebra-new-note` factory and built-in notes (`todo`, `fixed`, `comment`, `note`, `placeholder`).
  - `changes.typ` — track-changes primitives (`add`, `del`, `replace`, `hl`).
  - `margin.typ` — `page.foreground` margin overlay with adaptive side selection, clustering, and vertical collision avoidance.
  - `summary.typ` — count table, sanitized preview walker, and clickable detailed list (`document` / `type` / `author`).
  - `init.typ` — `zebra-init` show rule, `#outline()` replay suppression, native `@label` / `zebra-ref`, and `strict` checks.

## Technical Invariants

Keep the package simple, non-intrusive, and layout-stable. Preserve these invariants on every change:

1. **Consistent API**:
   - All 9 writing primitives share unified `by:` and `tag:` parameters (each accepts `none`, `str`, or `array` of `str`).
   - Do not shadow Typst built-ins (`highlight`, `ref`, `footnote`, etc.) in `lib.typ` exports.
   - Validate user-supplied options (`mode`, `sort`, `margin`, `summary`, `filter` keys, `lang`, and `zebra-new-note` kind) with explicit `assert` errors.
2. **PDF-Bookmark-Safe Live Prose**:
   - Typst's PDF bookmark plain-text extractor skips `context { ... }` blocks.
   - Live prose that must remain in final output and PDF bookmarks (`add`, `replace` new text, `hl`, and note `on:` anchors) MUST stay outside `context`, styled/stripped via a non-`context` show rule on `<__zm-span>` that honors `mode`, `filter`, and `types:` overrides.
   - Non-final annotations (`todo` bodies, `del`, `replace` old text, metadata) belong inside `context` so they are excluded from PDF bookmarks.
3. **Layout Parity (`revised` == `final`)**:
   - `revised` mode MUST keep identical line breaks, floats, and page numbers to `final` mode. Never inject inline width or spacing in `revised` mode; render review tags exclusively in `page.foreground`.
   - Treat mark `@label`/`zebra-ref` targets identically in `revised` and `final` modes so dangling references cannot cause layout drift.
4. **Zero `state.update` Chains for Counting**:
   - Never use per-mark `state.update` calls for numbering or collection (they hurt performance and risk Typst's 5-pass convergence limit). Emit `<zebra-mark>` `metadata` and derive numbers via `query`.
5. **Replay Safety & Preview Sanitization**:
   - Mark-owned `context` blocks carry the internal `<__zm-ctx>` label (never applied to `zebra-summary` or `zebra-margin-layer`) so `#zebra-suppress[...]` suppresses them synchronously via lexical `show <__zm-ctx>: none` and `show <__zm-span>: ...` rules without runtime `state.update` churn or multi-pass convergence failures.
   - `summary.typ` MUST sanitize replayed preview content (strip `.label`, neutralize headings/figures/footnotes/numbered equations/outlines/bibliographies/citations) and wrap in `zebra-suppress` so summaries never duplicate labels, outlines, bibliographies, bookmarks, footnotes, or counters. Share container-reconstruction traversal with `strip-mark-labels` via the shared walker in `core.typ`.
6. **Margin Layer Origin & Font Independence**:
   - Wrap `zebra-margin-layer` in `place(top + left, ...)` around a full-page `block(width: page-size.width, height: page-size.height, ...)` so `(0, 0)` stays pinned to the top-left page corner and composed `page.foreground` content is never displaced.
   - Built-in margin icons must render as vector graphics without relying on obscure Unicode glyphs or external fonts.
7. **Cross-Platform Repository Hygiene**:
   - Do not commit OS-specific or shell-coupled scripts (`.ps1`, `.bat`, `.sh` runners). Keep all verification commands portable via `typst`.

## Verification

Run verification directly with the cross-platform `typst` CLI (library supports Typst 0.13+; `typst eval` requires 0.15+, use `typst query` on 0.13–0.14). Write outputs outside the repository (e.g., `../zebra-check.pdf` or any temp path) so no build artifacts remain in the working tree:

```sh
# Compile examples across all 4 modes
typst compile --root . examples/demo.typ ../zebra-check.pdf --input mode=draft
typst compile --root . examples/demo.typ ../zebra-check.pdf --input mode=diff
typst compile --root . examples/demo.typ ../zebra-check.pdf --input mode=revised
typst compile --root . examples/demo.typ ../zebra-check.pdf --input mode=final
typst compile --root . examples/demo.typ ../zebra-check.pdf --input mode=draft --input lang=zh --input sort=author
typst compile --root . examples/demo-twocol.typ ../zebra-check.pdf --input mode=draft
typst compile --root . examples/demo-twocol.typ ../zebra-check.pdf --input mode=revised

# Compile self-checking test fixtures under tests/
typst compile --root . tests/test-modes.typ ../zebra-check.pdf --input mode=draft
typst compile --root . tests/test-modes.typ ../zebra-check.pdf --input mode=diff
typst compile --root . tests/test-modes.typ ../zebra-check.pdf --input mode=revised
typst compile --root . tests/test-modes.typ ../zebra-check.pdf --input mode=final
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=draft
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=diff
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=revised
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=final
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=draft --input numbering=false
typst compile --root . tests/test-notes-refs.typ ../zebra-check.pdf --input mode=draft --input filter-out=true
typst compile --root . tests/test-outline-bookmark.typ ../zebra-check.pdf --input mode=draft
typst compile --root . tests/test-outline-bookmark.typ ../zebra-check.pdf --input mode=final
typst compile --root . tests/test-outline-bookmark.typ ../zebra-check.pdf --input mode=draft --input bib-style=chicago-notes
typst compile --root . tests/test-margins-twocol.typ ../zebra-check.pdf
# Margin geometry variants: outside, left, right, align-right, ratio-rel-margin, nearest-cols, narrow, tiny-margin, bottom-clamp, tag-trunc, custom-fg, custom-fg-outside, custom-fg-before, custom-fg-after, binding-rtl, rtl-auto, ar-auto-rtl, em-margin, auto-height, revised-dedup, thesis-pages
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=outside
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=custom-fg-before
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=custom-fg-after
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=ar-auto-rtl
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=ratio-rel-margin
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=bottom-clamp
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=tag-trunc
typst compile --root . tests/test-margins-geometry.typ ../zebra-check.pdf --input variant=thesis-pages
typst compile --root . tests/test-filter-sort.typ ../zebra-check.pdf --input sort=author
typst compile --root . tests/test-filter-sort.typ ../zebra-check.pdf --input alice=true
# Filter cases: all, types-str, types-arr, by, tags, combo (also test --input mode=revised)
typst compile --root . tests/test-filters.typ ../zebra-check.pdf --input filter=all
typst compile --root . tests/test-filters.typ ../zebra-check.pdf --input filter=combo
typst compile --root . tests/test-filters.typ ../zebra-check.pdf --input filter=tags --input mode=revised
typst compile --root . tests/test-customization-i18n.typ ../zebra-check.pdf --input mode=draft
typst compile --root . tests/test-customization-i18n.typ ../zebra-check.pdf --input mode=final
typst compile --root . tests/test-customization-i18n.typ ../zebra-check.pdf --input mode=draft --input hl-none=true
typst compile --root . tests/test-customization-i18n.typ ../zebra-check.pdf --input mode=draft --input doc-lang=zh --input lang=en
typst compile --root . tests/test-customization-i18n.typ ../zebra-check.pdf --input mode=draft --input doc-lang=en --input lang=zh
typst compile --root . tests/test-no-init.typ ../zebra-check.pdf
# Double-init combos: draft-draft, draft-revised, strict-override, margin-none
typst compile --root . tests/test-double-init.typ ../zebra-check.pdf --input combo=draft-draft
typst compile --root . tests/test-double-init.typ ../zebra-check.pdf --input combo=draft-revised
typst compile --root . tests/test-double-init.typ ../zebra-check.pdf --input combo=strict-override
typst compile --root . tests/test-double-init.typ ../zebra-check.pdf --input combo=margin-none
typst compile --root . tests/test-empty.typ ../zebra-check.pdf --input case=zero --input mode=draft
typst compile --root . tests/test-empty.typ ../zebra-check.pdf --input case=zero --input mode=final
typst compile --root . tests/test-empty.typ ../zebra-check.pdf --input case=no-match --input mode=draft
typst compile --root . tests/test-stress-convergence.typ ../zebra-check.pdf --input mode=draft
typst compile --root . tests/test-stress-convergence.typ ../zebra-check.pdf --input mode=revised
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input unresolved=false
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input case=ref-in-note
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input case=strict-types-none
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=draft --input unresolved=true
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=diff --input unresolved=true

# Expected-failure strict & validation checks (must exit non-zero)
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input unresolved=true
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=revised --input case=placeholder
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input case=custom
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input case=filtered-todo
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=final --input case=dangling-ref
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=revised --input case=dangling-ref-revised
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=draft --input case=non-mark-ref
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input mode=draft --input case=missing-ref
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-mode
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-sort
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-margin
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-summary
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-filter
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-summary-sort
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-summary-filter
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-margin-layer
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-lang
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-new-note-empty
typst compile --root . tests/test-strict.typ ../zebra-check.pdf --input case=invalid-new-note-builtin

# Verify revised/final layout parity
# Typst 0.15+:
typst eval 'query(<end-marker>).first().value' --root . --in tests/test-modes.typ --input mode=revised
typst eval 'query(<end-marker>).first().value' --root . --in tests/test-modes.typ --input mode=final
# Typst 0.13–0.14:
typst query --root . tests/test-modes.typ '<end-marker>' --field value --input mode=revised
typst query --root . tests/test-modes.typ '<end-marker>' --field value --input mode=final
```

Always confirm:
- `revised` and `final` produce identical `<end-marker>` coordinates in both `test-modes.typ` and `test-stress-convergence.typ`.
- `test-outline-bookmark.typ` passes its in-document assertions (no duplicate `<zebra-mark>`, heading, figure, footnote, or label counts) and keeps PDF bookmarks clean.
- `test-strict.typ` fails compilation for unresolved `todo`/`placeholder`/custom `strict-types`, dangling mark references in `revised`/`final`, non-mark `zebra-ref`, and invalid options, while succeeding in `draft`/`diff` or when resolved.
- Generated `.pdf`/`.png`/`.svg` artifacts are never committed or left in the repository.

## Commit Style

All commits MUST strictly follow these rules:

- Use **Conventional Commits** format: `<type>: <subject>` or `<type>(<scope>): <subject>` (e.g., `feat: add anchored note support`, `fix(margin): pin foreground origin to top-left`, `docs: update README mode matrix`, `refactor(core): simplify filter matching`, `test: add outline bookmark fixture`, `chore: initialize repository`).
- Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- Keep the subject concise, lowercase, imperative, and without a trailing period.
- **Single-line commit message only — NO commit body.**
- **NO trailers of any kind** (never include `Co-authored-by:`, `Signed-off-by:`, `Generated-by:`, or any AI attribution lines).
