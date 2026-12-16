# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Before writing or reviewing code, read [`STYLE_GUIDE.md`](STYLE_GUIDE.md).** It is the source of truth for coding conventions, the barrel contract, theming, testing, and changelog policy. Before adding or changing public API, read [`style_guides/API_DESIGN.md`](style_guides/API_DESIGN.md), the forward-compatibility rules shared with the other Stream Flutter SDKs. See [`TESTING.md`](TESTING.md) for guidance on writing effective tests, and [`EFFECTIVE_DART_DOC.md`](EFFECTIVE_DART_DOC.md) — a vendored copy of Effective Dart's documentation guide — before writing any dartdoc; the style guide wins where they disagree. This file is a repo overview; the style guide is the rulebook.

## Project Overview

A Flutter monorepo managed with **Melos** containing:
- `packages/stream_core` — Pure Dart SDK (WebSocket, HTTP, models, utilities)
- `packages/stream_core_flutter` — Flutter UI component library with a full design system
- `apps/design_system_gallery` — Widgetbook-based interactive component showcase

## Public repository

This repository is public. Every commit, and every pull request, even a closed one, can be read by anyone, and removing content once it was pushed needs GitHub Support. Never add details of Stream's private backend or internal tooling, in code, docs, scripts, agent instructions or skills:
- database names, schemas, tables and columns;
- service names, ports, topology and internal hostnames;
- names, paths and layout of private repositories, and their binaries and flags;
- internal environment variables, feature flags, test profiles and credentials;
- logs, configs or command output from those systems.

The public API, as the SDK uses it, is fine. Tooling and agent skills that need backend internals, such as running the backend locally, belong in a private repository. If a change needs such details, stop and ask instead of committing them. The few references that already exist, such as where the web demos are deployed (see "Web deploys"), stay as they are: don't add detail to them.

## Common Commands

All commands use Melos and should be run from the repo root.

```bash
# Setup
melos bootstrap

# Linting & formatting
melos run lint:all          # analyze + format check
melos run analyze
melos run format
melos run format:verify     # check only, no changes
melos run check:barrels     # validate public-barrel contract (see Architecture)

# Testing
melos run test:all          # all tests with coverage
melos run test:dart         # stream_core only
melos run test:flutter      # stream_core_flutter only

# Golden tests
melos run update:goldens    # regenerate golden images

# Code generation (run after model/theme changes)
melos run generate:all
melos run generate:icons    # regenerate icon font from SVGs
melos run gen-l10n          # regenerate localizations
```

**Line width:** 120 characters (set in `analysis_options.yaml`).

### Icons

`StreamIcons` is generated: an icon font (`lib/fonts/stream_icons_font.otf`) plus
Dart constants, built by `melos run generate:icons` from the source SVGs in
`packages/stream_core_flutter/assets_source/icons/`. Those SVGs are copied from the
[design-system-tokens](https://github.com/GetStream/design-system-tokens/tree/main/assets/icons)
repo. Multicolor file-type icons are not part of the font — they ship as runtime
assets in `assets/file_type/` and are resolved by path by `StreamFileTypeIcon`.

Glyph code points are append-only and recorded in `assets_source/icon_log.g.txt`,
so adding, renaming or retiring an icon has consequences beyond the file you touch.
Never hand-edit the generated Dart, the font, or the log.

**Use the `update-icons` skill** for any icon work — it covers finding an icon
upstream, the naming and size conventions, RTL mirroring, deprecations, and the
file-type assets.

### Shared style guides

`style_guides/` holds the guides every Stream Flutter SDK follows (today `API_DESIGN.md`). The other SDKs carry a copy: on every change to `main`, the `sync_style_guides` workflow runs `scripts/sync_style_guides.dart` against stream-chat-flutter (`master`), stream-video-flutter (`v2`) and stream-feeds-flutter (`main`), and opens a PR in each whose copy changed. Edit the guides here only. They are self-contained: `STYLE_GUIDE.md` points at them, never the reverse, and a relative link out of `style_guides/` fails the workflow's PR check. A new file in the folder is synced automatically; a new target repository is a new entry in the workflow's matrix.

### CI runners

The `GetStream` organization has an IP allow list, and it refuses every GitHub API call made with a token from GitHub's standard runners (`ubuntu-latest`, `macos-latest`), reads included; pushing with git is refused too. Checking out (a git read) and OIDC sign-in (Codecov, the Google Cloud deploys) work there. So:

- A job that only checks out, builds, tests or deploys outside GitHub runs on a free standard runner.
- A job that calls the GitHub API, or pushes, runs on the static-IP group (`runs-on: { group: github-public-amd64 }`), which is billed per minute. Keep it small: do the heavy work in a free job and hand the result over, as `update_goldens.yml` and `pr_web_build.yml` do. GetStream/stream-actions-flutter's `bot-commit` and this repository's `flutter-web-pr-comment` are such calls; to commit files a free job made, upload them as an artifact and call the reusable `commit_artifact.yml` from GetStream/stream-actions-flutter.
- To skip work for unrelated changes, use the reusable `detect_changes.yml` from GetStream/stream-actions-flutter, which diffs with git, not `dorny/paths-filter`, which calls the API on pull requests. A gate's dependent job should still run when the gate fails, since a skipped required check passes; see the example in its header.

Pin every action to a full commit SHA with its version in a comment (`# main` for GetStream/stream-actions-flutter, which has no versions); Dependabot (`.github/dependabot.yml`) bumps them weekly, which for stream-actions-flutter is rare, since it seldom changes.

### Web deploys

The Flutter web demos are hosted at `https://flutter.getstream.io/<app>/`, set up in `GetStream/chat` under `infra/flutter-web`: prod at `/<app>/`, beta at `/<app>/beta/`, and pull requests labeled `build` at `/<app>/pr/<number>/`. Four composite actions in `.github/actions/` hold what every repository must do the same way, for this repository and for the other SDKs:

- `flutter-web-target` turns an app and flavor (`prod`, `beta`, `pr`) into the bucket path, the URL, the account to deploy as, and the `flutter build web` arguments: the base href and the `WEB_FLAVOR`, `WEB_STORAGE_PREFIX`, `WEB_HASH_URLS` and `WEB_PR_NUMBER` dart-defines.
- `flutter-web-deploy` signs in, uploads the build, and on prod and beta removes the app's pull request builds last deployed over 30 days ago.
- `flutter-web-remove` removes a pull request build, and `flutter-web-pr-comment` keeps the link comment on the pull request.

Each repository writes its own jobs around them: checkout, its own Flutter setup and build, and the job settings (environment, permissions, concurrency and, for pull request builds, the label conditions; `pr_web_build.yml` is the example to copy). Prod and beta jobs run in the GitHub environment `flutter-web`, limited to the branches and tags that publish; pull request jobs run in `flutter-web-pr`, without branch rules, as an account that can only write under `/<app>/pr/`.

Other repositories reference the actions as `GetStream/stream-core-flutter/.github/actions/<name>@<commit>`, so a change here reaches them only when they bump the commit: stream-video-flutter (`app-distribute.yml`, `pr_web_build.yml`) and stream-chat-flutter (`distribute_web.yml`, `pr_web_build.yml`). Keep changes to the actions' inputs and outputs backward compatible.

The gallery deploys as `design-system`: beta on every push to `main` (`publish_gallery.yml`), prod once a `stream_core_flutter` release is on pub.dev (`release_publish.yml`, after the `pub.dev` approval), and pull request builds through `pr_web_build.yml`.

All apps share one origin, so one browser storage. An app that stores anything in the browser prefixes every key with `WEB_STORAGE_PREFIX`.

## Design

UI components are designed in **Figma**. When implementing or modifying components, use the **Figma MCP** to inspect designs directly — check spacing, colors, typography, and component structure from the source rather than guessing.

## Deprecations

The policy itself lives in [`STYLE_GUIDE.md`](STYLE_GUIDE.md#clearly-mark-deprecated-apis): annotate with `@Deprecated('Use X instead.')`, add a `### 🛑 Breaking / Removals` CHANGELOG entry pointing at the replacement, and keep the deprecated API for at least one minor release.

On top of that, give every deprecated member a migration in `packages/stream_core_flutter/lib/fix_data.yaml` ([format docs](https://dart.dev/tools/dart-fix)) so consumers can move off it with:

```bash
dart fix --apply
```

Things worth knowing about that file:

- Dart only reads it at `lib/fix_data.yaml` or `lib/fix_data/*.yaml`. `element.uris` must list the library that declares the member **and** every barrel it is exported from (`core.dart`, `chat.dart`, `stream_core_flutter.dart`) — a transform whose uris miss the barrel the consumer actually imported never fires.
- Treat it as **append-only**. A transform's real value is carrying someone across the release that finally deletes the member, so it has to outlive the deprecation that motivated it. Never drop an entry just because the member is gone.
- A member reached only through generated code needs its own transform, and may not warn at all. `StreamIcons.copyWith(more: ...)` is the worked example: `copyWith` is generated onto the private `_$StreamIcons` mixin, which does not inherit the field's `@Deprecated`, so the call raises no warning while the field exists — its transform (`inMixin: "_$StreamIcons"`) only fires once the field is deleted and the call becomes an `undefined_named_parameter` error.
- **Verify a transform by running it, not by reading the YAML.** Write a throwaway file exercising each call shape (bare constant, instance field, constructor argument, `copyWith`), run `dart fix --dry-run`, then re-run with the transform removed to confirm the fix disappears — the analyzer offers generic "did you mean" fixes that are easy to mistake for your own.

## Architecture

### Public-Barrel Contract (`stream_core_flutter`)

The package exposes two narrow public barrels so non-chat Stream SDKs (video, feeds, ...) can pull in just the shared primitives without paying for chat code:

- `package:stream_core_flutter/core.dart` — shared UI primitives, theme tokens, the component factory. Safe for any Stream SDK.
- `package:stream_core_flutter/chat.dart` — chat-specific widgets (message bubble, composer attachments, reactions, ...). Chat SDKs import this **alongside** `core.dart`.
- `package:stream_core_flutter/stream_core_flutter.dart` — deprecated convenience barrel that re-exports both. Will be removed at 1.0.0.

Rules enforced by `melos run check:barrels` (config at `packages/stream_core_flutter/check_barrels.yaml`, and wired into CI):

1. Every public file under `lib/src/` must appear in exactly one barrel. No duplicates, no orphans, no dangling exports.
2. No file under `lib/src/` may import a public barrel (`core.dart`, `chat.dart`, `stream_core_flutter.dart`). Use a specific relative import to the source file instead — barrels are for **consumers**, not internal code.
3. Anything under an `internal/` directory listed in `check_barrels.yaml`'s `internal_dirs` is excluded from coverage. Use this for figma-generated tokens and other implementation-only artefacts.

When adding a new public widget or theme: create the file under `lib/src/...`, then add an `export 'src/.../my_file.dart';` line to either `core.dart` or `chat.dart`. The check fails on PR if you forget.

### Theme System (`stream_core_flutter/lib/src/theme/`)

Uses `theme_extensions_builder` to generate Material 3 theme extensions. The hierarchy is:

1. **Primitives** — raw design tokens: colors, typography, spacing, radius, icons
2. **Semantics** — semantic mappings (e.g., `primaryColor`, `bodyText`)
3. **Component themes** — per-widget theme classes (50+ components), defined in `theme/components/`
4. **Tokens** — light/dark concrete values in `theme/primitives/internal/tokens/`, copied by hand from the design-token repo and not part of the public API (see [Design tokens](#design-tokens))

Generated files have `.g.theme.dart` extension. After modifying `.theme.dart` files, run `melos run generate:flutter`.

### Design tokens

Colors originate in [design-system-tokens](https://github.com/GetStream/design-system-tokens),
the same repo the icons come from. `theme/primitives/internal/tokens/{light,dark}/stream_tokens.dart`
holds the vendored values; it is maintained by hand, is not part of the public API,
and only `stream_colors.dart` and `stream_color_scheme.dart` read it. Dimensions
live beside it in `internal/tokens/stream_tokens_dimensions.dart` — one
mode-independent copy, read by `StreamSpacing`, `StreamRadius`,
`StreamLineHeight` and `StreamFontWeight`. Font sizes are the one group that
differs per platform, so they mirror upstream's flavor split in
`internal/tokens/{android,ios}/stream_tokens_font_size.dart` and feed the two
`StreamFontSize` scales.

Only the **root semantics** are mapped to a `StreamColorScheme` field. Upstream's
derived tokens (`badge/*`, `button/*`, `avatar/*`) get no field — components
re-derive them from `colorScheme.*` in their own defaults. `StreamColorScheme` is
exported from `core.dart`, so every field on it is public API.

`melos run check:tokens` fails on a vendored constant nothing reads, and on
`light/` and `dark/` disagreeing about which constants exist — so add a constant
only when a field or class will read it, and let CI catch the rest.

A field's dartdoc comes from the token's own `$description` in the upstream JSON —
quote it rather than inventing prose, but resolve the aliases first, since a
description tracks the token's own light/dark progression and not a comparison
with the sibling it names.

**Use the `update-design-tokens` skill** when syncing a token change or assessing
an upstream PR — it covers the naming rules, how a field default should resolve,
and how to read a change without drowning in the generator's re-sort noise.

### Component Structure (`stream_core_flutter/lib/src/components/`)

Components are organized by category: `avatar/`, `buttons/`, `badge/`, `list/`, `message_composer/`, `emoji/`, `context_menu/`, `controls/`, `common/`, `accessories/`.

Each component typically has:
- A widget file
- A theme file in `theme/components/`
- A golden test in `test/components/<name>/`
- A Widgetbook use-case in `apps/design_system_gallery/`

### stream_core Package

Pure Dart. Key modules:
- `src/ws/` — WebSocket client with reconnect/backoff logic (RxDart-based)
- `src/api/` — Dio HTTP client with interceptors
- `src/attachment/` — File upload and CDN client
- `src/query/` — Query builders and filter models
- `src/logger/` — Structured logging
- `src/user/` — User models and token management

### Golden Testing

Golden tests use **Alchemist** (`^0.13.0`). Goldens are stored under:
- `test/components/<name>/goldens/ci/` — for CI
- `test/components/<name>/goldens/macos/` — for local macOS development

Golden tests are tagged with `golden` in `dart_test.yaml`. Run `melos run update:goldens` to regenerate after visual changes.

### Code Generation

- **json_serializable** — model serialization (`.g.dart` files)
- **build_runner** — orchestrates all generation
- **theme_extensions_builder** — generates theme extension classes (`.g.theme.dart`)
- **widgetbook_generator** — auto-generates Widgetbook entries

After any model or theme annotation changes, run the appropriate generate command before running tests.
