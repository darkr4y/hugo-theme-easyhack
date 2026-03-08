# Hugo Theme Scaffold Design (EasyHack)

## Context
Current workspace already has a working Hugo theme skeleton (`layouts/`, `static/`, `archetypes/`, `theme.toml`) and is in use at `www.blackh4t.org`. The next goal is to elevate it into a standard publishable Hugo theme scaffold while preserving existing behavior.

## Goals
- Build a standard, maintainable Hugo theme framework for iterative development.
- Keep existing layout behavior running while improving structure and defaults.
- Add an `exampleSite` so anyone can run and validate the theme quickly.
- Normalize naming to match common Hugo ecosystem conventions.

## Non-Goals
- No large visual redesign in this phase.
- No heavy JS/CSS framework migration yet.
- No CI/CD pipeline setup yet.

## Naming Strategy
- Theme display name: `EasyHack`.
- Theme identifier (docs/config): `hugo-theme-easyhack`.
- Compatible with current folder name, while documenting recommended repository naming.

## Target Architecture
1. Keep and stabilize existing structure
- `layouts/`
- `static/`
- `archetypes/`
- `theme.toml`

2. Add standard scaffold directories
- `assets/css/`, `assets/js/` for Hugo Pipes-ready resources
- `i18n/` for localization keys
- `data/` for data-driven modules
- `config/_default/` for reusable theme config templates
- `exampleSite/` for runnable demo site

3. Improve template robustness
- Ensure key params have template fallbacks (`default`) to avoid empty-value issues.
- Keep existing page types functional: home/list/single/search/404.

## Data & Rendering Flow
- `exampleSite/hugo.toml` sets `theme = "easyhack-theme"` for local run compatibility.
- Templates read `.Site.Params` and `.Site.Menus` with safe defaults.
- Static images remain under `static/`.
- Future-ready assets live under `assets/` for pipeline migration.

## Documentation Plan
- Add `README.md` with:
  - Theme name and purpose
  - Installation
  - Run with `exampleSite`
  - Minimal config sample
  - Supported Hugo version baseline

## Validation Criteria
- `hugo --source exampleSite` builds successfully.
- Home/list/single/search/404 render without template errors.
- New users can run the demo from README instructions.

## Risks & Mitigations
- Risk: breaking existing page rendering while restructuring.
  - Mitigation: keep current layouts and only add compatibility wrappers/defaults.
- Risk: naming mismatch across docs/config.
  - Mitigation: enforce one naming convention in `theme.toml` and `README`, while retaining runtime compatibility.

## Execution Notes
- Use TDD-style verification for scaffold behavior: first define expected structure/build checks, run failing checks if applicable, then implement minimal passing changes.
- After scaffold completion, initialize git repository in this directory as requested.
