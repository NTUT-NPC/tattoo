<!-- markdownlint-disable no-inline-html first-line-heading -->

<p align="center">
  <img src="doc/icon.svg" alt="Tattoo Logo" align="center" width="128" height="128">
</p>

<h1 align="center">Tattoo</h1>

<p align="center">
  A modern reimplementation of TAT — the course helper app for Taipei Tech students
</p>

<p align="center">
  <a href="https://ntut.club"><img
    alt="An NPC Project"
    src="https://img.shields.io/badge/An_NPC_Project-333?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAzMiAzMiIgZmlsbD0iI2ZmZiI%2BPHBhdGggZD0iTTQgNHYyNGw4LTggMTYgOFY0bC04IDh6Ii8%2BPC9zdmc%2B"
  ></a>
  <a href="https://flutter.dev"><img
    alt="Made with Flutter"
    src="https://img.shields.io/badge/made_with-flutter-027DFD?logo=flutter"
  ></a>
  <img
    alt="Works on my machine"
    src="https://img.shields.io/badge/works_on-my_machine-dark_green"
  >
  <a href="https://translate.ntut.app"><img
    alt="Weblate Translation Progress"
    src="https://hosted.weblate.org/widget/tattoo/svg-badge.svg"
  ></a>
</p>
  
**Help us translate!** We use [Weblate](https://translate.ntut.app) to manage localizations. Join the project and help us bring Tattoo to your language!
  
## What is this?

Project Tattoo is a work-in-progress Flutter app that helps Taipei Tech (NTUT) students access their course schedules and academic information. This is a ground-up reimplementation with a focus on:

- Modern, maintainable code — Clean architecture and best practices
- Developer-friendly — Easy for future club members to understand and contribute
- Concise implementation — No unnecessary complexity

## Getting Started

This project uses [mise](https://mise.jdx.dev/) to manage development tools (Flutter, Java, Ruby).

```bash
# Install and activate mise (if not already)
# See: https://mise.jdx.dev/getting-started.html

# Install Flutter, Java, and Ruby
mise install

# Install Flutter dependencies
flutter pub get

# (Optional) Install Ruby dependencies for fastlane
bundle install

# Run the app
flutter run
```

## Firebase & Credentials

This project uses a private Git repository to manage sensitive credentials (signing keys, service accounts, and Firebase configuration files).

1. **Request Access:** Contact the maintainers for access to the `tattoo-credentials` repository.
2. **Configure `.env`:** Copy `.env.example` to `.env` and fill in the `MATCH_GIT_URL` and `MATCH_PASSWORD`.
3. **Fetch Configs:** Run `dart run tool/credentials.dart fetch`. The tool decrypts the staging and production Firebase configurations directly into their flavor-specific paths and installs the shared Android keystore and service account.

### Firebase Setup (Maintainers only)

If you need to reconfigure Firebase:

1. Install the [Firebase CLI](https://firebase.google.com/docs/cli).
2. Install the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup).
3. Run FlutterFire CLI separately for each flavor, writing Dart output to `lib/firebase_options_staging.dart` or `lib/firebase_options_production.dart` and supplying the matching native identifiers, output paths, and iOS build configuration. Do not overwrite the handwritten `lib/firebase_options.dart` selector.
4. Encrypt each native Firebase file to its matching path under `firebase/staging/` or `firebase/production/` with `dart run tool/credentials.dart encrypt <file> <path_in_repo>`.

## Build Flavors

Tattoo has two native Flutter flavors:

| Flavor | Android application ID | iOS bundle ID | Name and icon |
| --- | --- | --- | --- |
| `staging` | `club.ntut.tattoo` | `club.ntut.tattoo` | Tattoo, outlined wireframe T |
| `production` | `club.ntut.npc.tat` | `com.npc.tatFlutter` | TAT, filled T |

Staging is the default flavor. Select production explicitly:

```bash
flutter run --flavor staging
flutter build appbundle --flavor production
flutter build ipa --flavor production
```

PR previews and daily releases always build `staging`; the production release workflow always builds `production`.

## Campus map links

Select an indoor space and use **Share map space**. Tattoo (`staging`) shares
`https://tattoo.ntut.app/campus-map`; TAT (`production`) shares
`https://tat.ntut.app/campus-map`. The link opens the selected space after sign-in.
In a browser, staging redirects to `https://ntut.app/beta` and production
redirects to `https://ntut.app/`.

The Android and iOS association files deploy with the
[`tat-deeplink-hosting`](https://github.com/NTUT-NPC/tat-deeplink-hosting) Worker.
Both iOS App IDs and signing profiles must support **Associated Domains**.

## Campus Wi-Fi

Campus Wi-Fi setup supports Android and physical iPhones/iPads under the `showWifiButton` flag. It uses securely saved portal credentials; demo mode has no saved password.

Setup and compatibility-save errors show failure feedback and leave the assistant available for retry.

- **Android:** network suggestions, explicit compatibility-mode saving, and manual setup. Denied suggestion permission offers **Wi-Fi Control Permission**, never automatic compatibility saving.
- **iOS:** user-approved persistent PEAP configuration with system certificate trust restricted to NTUT server names. Credential changes require renewed consent; Apple's API leaves PEAP inner authentication to negotiation.
- **Removal:** available without signing in; removes only app-owned configurations and disables automatic credential refresh, even on failure. Cancel changes nothing. Android compatibility/manual networks must be forgotten in system Wi-Fi settings; iOS acknowledges a removal request, not confirmed deletion.
- **Verification:** accepted setup does not prove connectivity. Check **Settings > Wi-Fi** on campus. iOS has no public Wi-Fi settings shortcut, and simulator configuration is unsupported.

Both iOS App IDs and signing profiles need **Hotspot Configuration** (`ios/Runner/Runner.entitlements`). Physical-device authentication and certificate validation require on-campus verification. See [AGENTS.md](AGENTS.md) for the shared repository and OS-selected provisioner architecture.

## HTML Snapshot Capture

Developers can capture raw NTUT HTML/XML responses for parser work:

```bash
# List supported Service-layer capture presets
dart run tool/html_snapshot.dart list

# Capture a known page using test/test_config.json
dart run tool/html_snapshot.dart capture student_query.profile -m "profile parser baseline"

# Capture multiple known pages
dart run tool/html_snapshot.dart capture student_query.profile course.semester_list -m "semester start samples"

# Capture every preset that can be resolved without explicit IDs
dart run tool/html_snapshot.dart capture -a -m "routine parser refresh"

# Capture a custom request with the same service client settings
dart run tool/html_snapshot.dart raw QryBasisData.jsp --service student_query -m "custom profile page check"
```

The tool reads `test/test_config.json`. If the file is missing, copy `test/test_config.json.example` to `test/test_config.json` and fill in `NTUT_TEST_USERNAME` and `NTUT_TEST_PASSWORD`.

Captured files are written under `tmp/html_snapshot/` with the service name prefixed in the file name. Each file starts with a commented metadata block containing a raw-capture warning, `preset`, `request_url`, `fetchtime`, `message`, and a parser expected-result TODO; use `-m/--message` to describe why the sample was kept. If no message is provided, the tool writes a `message:` TODO placeholder that must be replaced before promotion. The parser expected-result TODO is separate from `message` and may remain until the HTML-based test code is complete. This directory is local-only and ignored by git. Do not commit raw captures; de-identify them before promoting any sample into a fixture or documentation, and do not submit a promoted snapshot without a meaningful `message`. `capture -a` skips presets that require explicit identifiers, such as a course, teacher, classroom, or syllabus ID.

When adding new Service-layer parser requests, add or update capture presets in `tool/html_snapshot/presets.dart`.

## Portal Endpoints Scraper

Developers can scrape all available subsystem endpoints and their corresponding `apOu` SSO codes from the NTUT portal:

```bash
# Scrape and print as plain text table using test/test_config.json
dart run tool/scrape_portal.dart

# Scrape and print as formatted JSON
dart run tool/scrape_portal.dart -f json

# Scrape and write output directly to a JSON file
dart run tool/scrape_portal.dart -f json -o tmp/portal_endpoints.json

# Pass username via command line and password via environment variable
NTUT_PORTAL_PASSWORD=<password> dart run tool/scrape_portal.dart -u <username>
```

The scraper logs in to the NTUT portal using the mobile App User-Agent flow to bypass the web login captcha, fetches the portal tree page (`aptreeMain.do`), extracts the SSO targets, and deduplicates the results automatically.

### Command Options & Usage

Run the tool using Dart:

```bash
dart run tool/scrape_portal.dart [arguments]
```

#### Available Arguments:

- `-u, --username`: NTUT portal username (can also be set via `NTUT_PORTAL_USERNAME` or `NTUT_TEST_USERNAME` environment variables).
- `-c, --config`: Path to config JSON (defaults to `test/test_config.json` if credentials aren't passed via CLI or env variables).
- `-f, --format`: Output format, either `text` (default) or `json`.
- `-o, --output`: Path to write the output content. Prints to standard output if omitted.
- `-h, --help`: Displays help info.

Password must be supplied either via the config file or via the `NTUT_PORTAL_PASSWORD` / `NTUT_TEST_PASSWORD` environment variables to prevent command history leaks.

## Local Development

**Android SDK:** Install [Android Studio](https://developer.android.com/studio) or let Flutter download SDK components automatically on first build.

**VS Code users:** See [.vscode/README.md](.vscode/README.md) for project-specific setup instructions.

**Contributors:** See [CONTRIBUTING.md](CONTRIBUTING.md) for commit and branch guidelines.

## Project Context

Check [AGENTS.md](AGENTS.md) to see detailed architecture notes, implementation status, and future plans.

This project exists alongside two other implementations:

- [NEO-TAT/tat_flutter](https://github.com/NEO-TAT/tat_flutter) — The original TAT app
- [NTUT-NPC/tat2_flutter](https://github.com/NTUT-NPC/tat2_flutter) (QAQ) — A feature-rich alternative with offline mode, smart session management, and advanced UI

Project Tattoo aims to take lessons learned from both and create a clean, maintainable foundation for future development.

## License

Copyright (C) 2026 NTUT Programming Club (NTUT-NPC)

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

See [LICENSE](LICENSE) for details.
