# Changelog

## [0.5.2] - 2026-12-18

### Changed
- Updated `assets/checklist.rst` to reflect the latest checklist items.
- Updated `assets/tools.json` with the latest ecosystem tools data.

## [0.5.1] - 2026-12-14

### Added
- Added the Archify architecture build pipeline (`docs/architecture/archify/archify-build.sh`) with Google-style English comments to validate and deliver architecture JSON views into HTML artifacts and generate `index.html`.
- Added five validated Archify architecture views for `datapackverse`: `01-context`, `02-structure`, `03-flows`, `04-states`, and `datapackverse`.

## [0.5.0] - 2026-12-07

### Added
- Modular Flutter dashboard (`lib/`) with ecosystem summary cards, per-category progress bars, search, and category filter chips.
- Separate `Refresh` (fast local `assets/tools.json` reload) and `Sync` (runs `python3 script/generate_checklist.py` and reloads updated data) actions.
- Bundled Vazir font (`assets/fonts/vazir.ttf`) with RTL support in the Flutter app.
- Added `CONTRIBUTING.md` and `LICENSE`.

### Changed
- Moved `tools.json` and `checklist.rst` into `assets/` and `generate_checklist.py` into `script/`, updating path resolution in `script/generate_checklist.py`.
- Updated `VERSION` to `0.5.0` and expanded `.gitignore` for Flutter/Dart, Python, and IDE artifacts.
