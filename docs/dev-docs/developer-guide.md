# WordBuds Developer Guide

Author: Gavin Ward

This is the developer handoff guide for [Baby Words Tracker (WordBuds)](https://github.com/Baby-Words-Tracker/Baby_Words). It covers project setup, architecture, configuration, coding standards, troubleshooting, and local testing. **The development backend in this guide is the Firebase Emulator Suite, not the live research backend.**

> **Emulator-support prerequisite:** The `USE_FIREBASE_EMULATORS` implementation was developed separately on `feature/firebase-emulators` (commit `edfe59a`). These instructions require that implementation to be in your checkout. Until it is merged or otherwise available to you, stop before launching the app: a checkout containing only the old commented-out `setupFirebaseEmulators()` call will ignore the flag and may connect to production. This documentation does not merge or publish that branch.

## Contents

- [Project overview](#project-overview)
- [Local setup from scratch](#local-setup-from-scratch)
- [Required software and versions](#required-software-and-versions)
- [Environment configuration](#environment-configuration)
- [Codebase structure](#codebase-structure)
- [Known gotchas and caveats](#known-gotchas-and-caveats)
- [Coding and style standards](#coding-and-style-standards)
- [Running tests locally](#running-tests-locally)

## Project overview

WordBuds supports child speech-development research for the University of Alabama Literacy Education & Cognitive Science Lab (LECS). Parents create profiles, add children, record words and phrases, associate media, and view language-development analytics. Researcher and administrator access depends on role and authorization rules.

This repository contains:

1. **Flutter client:** `baby_words_tracker/`, primarily targeting Android and iOS. Firebase web options also exist, but web has feature limitations and is not built by the current CI workflow.
2. **Firebase backend:** `firebase-project/`, containing Firestore rules, JavaScript functions for privileged operations and account provisioning, and Python functions for word processing.

The researcher/admin dashboard has its own repository: [Baby-Words-Researcher-Dashboard](https://github.com/Baby-Words-Tracker/Baby-Words-Researcher-Dashboard). Its setup is outside this guide.

### Development architecture

```text
Flutter pages/widgets
        |
        v
Provider services and repositories
        |
        +--> Auth emulator :9099       Accounts, tokens, custom claims
        +--> Firestore emulator :8080  Profiles, children, words, trackers
        +--> Functions emulator :5001  Provisioning, sharing, privileged actions
        +--> Device documents folder   Parent-local media and manifest
```

`lib/main.dart` initializes Firebase, applies emulator routing, and then creates the Provider service graph. Configure endpoints **before** any service starts reading data or subscribing to authentication changes. Callable functions enforce their own permissions; Firestore rules enforce client database access. Admin SDK operations in backend functions bypass Firestore rules, so rules alone do not secure those functions.

## Local setup from scratch

Commands below use a macOS/Linux-style shell. Windows developers can use equivalent PowerShell commands, including `venv\Scripts\Activate.ps1` for Python activation. iOS development requires macOS.

### 1. Install prerequisites

Use the versions and installation references in [Required software and versions](#required-software-and-versions). Install Flutter, add its `bin` directory to `PATH`, install Node.js 22, Python 3.10, and Java 21+, and choose an Android or iOS development target.

Verify the tools before continuing:

```bash
git --version
flutter --version
flutter doctor -v
node --version
npm --version
python3.10 --version
java -version
npm install -g firebase-tools
firebase --version
```

Resolve `flutter doctor` problems for your chosen platform. You do not need every platform installed. First-time package, emulator, and NLP-model downloads require internet access.

### 2. Clone the repository and check emulator support

```bash
git clone https://github.com/Baby-Words-Tracker/Baby_Words.git
cd Baby_Words
```

Check that `baby_words_tracker/lib/config/firebase_emulator_config.dart` exists and that `lib/main.dart` calls its `configure()` method before `runApp`. If either is missing, obtain the emulator-support changes described at the top of this guide before proceeding. Passing a Dart define to code that does not read it provides **no isolation**.

### 3. Prepare the Flutter client

From the repository root:

```bash
cd baby_words_tracker
flutter pub get
flutter devices
cd ..
```

Use the checked-in Firebase platform configuration for normal emulator development. Do **not** run `flutterfire configure`, create a cloud project, or obtain production service-account keys just to use the local backend.

**Android:** Install Android Studio, the Android SDK and command-line tools, and an emulator image. Accept SDK licenses with `flutter doctor --android-licenses`, create/start an Android Virtual Device in Device Manager, and confirm it appears in `flutter devices`. Use the checked-in Gradle wrapper, not a separately installed Gradle.

**iOS:** Install Xcode and its iOS Simulator runtime, complete Xcode's first-launch setup, and install Ruby/Bundler and CocoaPods. The project's `ios/Gemfile` specifies CocoaPods `~> 1.15` (at least 1.15, below 2.0). After `flutter pub get`, run:

```bash
cd baby_words_tracker/ios
bundle install
bundle exec pod install
open -a Simulator
cd ../..
```

Open `baby_words_tracker/ios/Runner.xcworkspace`, not just the `.xcodeproj`, when using Xcode. The Podfile targets iOS 15.0 or newer. Physical iOS devices additionally require signing configuration for the Runner and any widget extension.

### 4. Install backend dependencies

From the repository root:

```bash
cd firebase-project
npm ci
cd functions
npm ci
cd ../functions_python
python3.10 -m venv venv
source venv/bin/activate
python -m pip install -r requirements.txt
python setup_nltk.py
python -c "import spacy; spacy.load('en_core_web_sm'); spacy.load('es_core_news_sm'); print('spaCy models ready')"
cd ..
```

Both npm installs matter: the parent package supplies `@google-cloud/storage`, which JavaScript functions import. Python requirements include English and Spanish spaCy models. `setup_nltk.py` downloads and checks the language corpora used by processing, including WordNet, multilingual WordNet, Brown, and the universal tagset.

Keep the Python environment active in the backend terminal. If installation fails, resolve it before starting functions; do not silently skip dependencies or replace pinned versions. For a fresh terminal, reactivate it from the repository root with `source firebase-project/functions_python/venv/bin/activate`.

### 5. Start the emulator backend — terminal A

From `firebase-project/`:

```bash
firebase emulators:start --only auth,firestore,functions --project baby-word-tracker
```

The project ID must match the client's checked-in configuration. Here it is the **local namespace**, not a request to deploy. Do not use `firebase deploy` for local development. Production Firebase login or project ownership is not a routine prerequisite for these local services.

Expected result: Auth, Firestore, and Functions report readiness, both JavaScript and Python function codebases load without errors, and the CLI prints the Emulator UI URL (normally `http://127.0.0.1:4000`). A running UI alone does not prove functions loaded successfully. Keep this terminal running.

### 6. Launch the client — terminal B

Open a second terminal in `Baby_Words/baby_words_tracker/`:

```bash
flutter devices
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

Choose your simulator/emulator, or specify its ID with `-d <device-id>`. To try the web client with its limitations:

```bash
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATORS=true
```

**Always include the flag for this workflow.** Without it, the app retains its live Firebase configuration. Restart the process when changing Dart defines; hot reload is not sufficient. Emulator mode is rejected in profile/release builds.

### 7. Verify a successful first run

1. Confirm the Flutter startup log lists local Auth, Firestore, and Functions endpoints.
2. Use a fresh development simulator/app sandbox and create a **synthetic** parent account. Never use a participant's credentials or research data.
3. Check the account in Emulator UI's Authentication tab and the corresponding `UserProfile` in Firestore. The local `addDefaultClaim` auth trigger should create the profile with role `parent` and status `active`.
4. Use the emulator's printed verification link/code rather than expecting a real email or SMS. Complete the required profile, privacy, and consent steps.
5. The survey URL is an external Qualtrics service, **not** an emulator. Do not submit invented responses to the real study. For ordinary local feature testing, set `surveyCompleted: true` on the synthetic profile in the **local Emulator UI** to satisfy child-creation rules. This is a test fixture shortcut, not verification of the survey workflow.
6. Add a test child and word, then confirm their documents appear in local Firestore. A screen update alone is not evidence of a server-side save.

## Required software and versions

| Tool | Version / requirement | Installation or verification |
|---|---|---|
| Flutter | Reference development SDK: **3.47.8 stable** | [Flutter SDK archive](https://docs.flutter.dev/install/archive); `flutter --version` |
| Dart | Reference SDK: **3.13.7**, bundled with Flutter above | Do not install separately; `dart --version` |
| Node.js / npm | **Node 22**, as specified by `functions/package.json`; bundled npm | [Node downloads](https://nodejs.org/en/download); `node --version` |
| Java | **JDK 21+** for current emulator tooling; use a JDK compatible with the checked-in Gradle wrapper | [Emulator installation](https://firebase.google.com/docs/emulator-suite/install_and_configure); `java -version` |
| Python | **3.10**, matching `python310` in Firebase config | [Python downloads](https://www.python.org/downloads/); `python3.10 --version` |
| Firebase CLI | Install `firebase-tools`; no CLI version is pinned in this repository | `npm install -g firebase-tools`; record `firebase --version` when reporting failures |
| Android tooling | Android Studio, SDK, command-line tools, emulator image | [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup); `flutter doctor -v` |
| iOS tooling | macOS, Xcode with simulator runtime, Ruby/Bundler; CocoaPods **>=1.15, <2.0** | [Flutter iOS setup](https://docs.flutter.dev/platform-integration/ios/setup); `bundle exec pod --version` from `ios/` |
| Browser | Chrome for optional web development | `flutter devices` |
| Git | Available on `PATH` | `git --version` |

The reference Flutter/Dart SDK successfully resolved packages and ran local tests for the emulator-support implementation; this is **not** a claim that every native build or emulator workflow was validated. Xcode 26.6 and CocoaPods 1.17.0 were present on the documentation author's machine, but native builds were not checked. The project does not pin an exact Xcode version.

`pubspec.yaml` declares Dart `^3.5.4`, meaning `>=3.5.4 <4.0.0`, but dependencies can require a newer SDK. The locally resolved lockfile required Dart `>=3.13.0` and Flutter `>=3.47.0`. **`pubspec.lock` is currently ignored and not tracked**, so a fresh clone resolves packages anew; it does not reproduce that local lockfile automatically. Start with the reference SDK, inspect resolution errors, and coordinate dependency changes rather than editing the lockfile by hand. CI also follows the floating stable Flutter channel.

## Environment configuration

### Compile-time client settings

| Dart define | Default | Development use |
|---|---|---|
| `USE_FIREBASE_EMULATORS` | `false` | Set to `true` for every emulator-backed app launch |
| `FIREBASE_EMULATOR_HOST` | Android emulator: `10.0.2.2`; iOS Simulator/web: `127.0.0.1` | Override with a hostname or IPv4 address for a physical device; omit scheme, port, and path |

These are Dart compile-time values, not shell environment variables or `.env` settings. Ports are fixed by the client implementation to match `firebase-project/firebase.json`:

| Service | Local port |
|---|---|
| Authentication | 9099 |
| Firestore | 8080 |
| Functions | 5001 |

There is no Hosting emulator configured in **this backend file**. `flutter run` serves the development client; do not confuse the separate `baby_words_tracker/firebase.json` hosting configuration with the backend configuration.

For a physical device on a trusted private network:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true \
  --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.5
```

Replace the example address with your computer's LAN IPv4 address. Set each backend emulator's `host` to `0.0.0.0` in the `emulators` section of `firebase-project/firebase.json` only when remote access is needed, allow those ports through the firewall, and grant local-network access on iOS if prompted. The emulator branch supplies Android debug HTTP access and iOS local-network configuration. Keep loopback-only access otherwise; **never expose emulators publicly**.

### Firebase configuration and isolation limits

The checked-in `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist` identify `baby-word-tracker`. Do not replace these with production credentials or regenerate them for routine emulator use. Firebase client API keys are public client identifiers, not authorization controls. Never commit service-account keys, private keys, passwords, or tokens.

Once routed, Auth, Firestore, and callable Functions do not fall back to their live endpoints when an emulator stops. Firestore can queue writes in memory while disconnected. Disk persistence is disabled in emulator mode, including when repositories are created. Auth sessions can persist, so use a separate development app sandbox rather than switching a participant installation between modes.

**This is not a completely offline sandbox.** Remote push registration/listeners are skipped because FCM has no emulator; local reminders remain available. Native Firebase initialization, external surveys, mail apps, and any other non-emulated integration are outside the routing switch. Backend code using external services also needs review before being exercised.

### Backend, accounts, and fixtures

`firebase-project/firebase.json` loads `firestore.rules`, JavaScript functions from `functions/`, and Python functions from `functions_python/`. The Functions emulator supplies local Auth/Firestore routing to the Admin SDK. Do not point `GOOGLE_APPLICATION_CREDENTIALS` at production credentials for this workflow.

Role-sensitive behavior uses both custom claims and profile fields. A synthetic researcher/admin fixture may need both configured consistently using local administrative tooling; changing only the profile is not proof that a callable function will authorize it. The default account-creation trigger only provisions parents.

Emulator data is temporary unless exported. To preserve **synthetic fixtures only**, stop the suite and restart from `firebase-project/` with:

```bash
firebase emulators:start --only auth,firestore,functions \
  --project baby-word-tracker --export-on-exit=./emulator-sources/local
```

On subsequent runs, include `--import=./emulator-sources/local` with the same command. `emulator-sources/*` is already ignored. Never use production research exports as fixtures. Review `git status` after installing tools or generating assets; do not assume all virtual environments or downloaded corpora are ignored.

## Codebase structure

```text
Baby_Words/
├── baby_words_tracker/
│   ├── lib/
│   │   ├── auth/                 Authentication, profile and onboarding coordination
│   │   ├── config/               Emulator switch (requires emulator-support changes)
│   │   ├── data/
│   │   │   ├── models/           Domain models and Firestore serialization
│   │   │   ├── repositories/     Shared database access abstraction
│   │   │   ├── services/         Profiles, children, words, notifications, exports
│   │   │   └── listeners/        Firestore document subscriptions
│   │   ├── pages/                Screens, onboarding, tutorial, shared widgets
│   │   ├── video/                Parent-local media selection and persistence
│   │   ├── util/                 Navigation, roles, flags, shared helpers
│   │   ├── l10n/                 Localization
│   │   ├── src/home_widget/      Home-screen widget integration
│   │   └── main.dart             Firebase initialization and Provider graph
│   ├── test/                     Models, services, widgets, fake data-flow tests
│   ├── assets/                   Word data, norms, LECS artwork
│   ├── android/, ios/, web/       Platform configuration and native runners
│   ├── pubspec.yaml               Dependencies and asset declarations
│   └── analysis_options.yaml      Analyzer and lint configuration
├── firebase-project/
│   ├── firestore.rules            Client database authorization
│   ├── functions/                 JavaScript auth triggers and callable functions
│   ├── functions_python/          NLP processing, requirements, corpus setup
│   └── firebase.json              Backend codebases and emulator ports
├── .github/workflows/flutter.yml  Flutter analysis, tests, debug Android build
├── docs/dev-docs/                 Developer handoff documentation
└── README.md
```

### Where to make changes

- **Screens/interactions:** `lib/pages/`, shared UI components, and corresponding widget tests.
- **Business/data operations:** `lib/data/services/`; use Provider and constructor injection instead of constructing clients inside widgets.
- **Schema:** model `toMap`/`fromMap` logic, service queries, rules, backend functions, and fixtures must change together.
- **Authentication/onboarding:** `lib/auth/`, onboarding screens, `UserProfile`, and local account-provisioning functions.
- **Database primitives:** `IFirestoreRepository` / `FirestoreRepository` and `data/listeners/`.
- **Local media:** the `MediaStorageService` imported from `video/media_storage_service.dart` by `main.dart`. Files live under the application documents directory in `parents/<parentId>/videos/` with a JSON manifest; this is separate from Firestore.

Current collections include `UserProfile`, `Child`, `Word`, and `Child/<childId>/WordTracker` and `PhraseTracker`. Legacy `Parent`, `Researcher`, and `User` collections remain readable during migration, but their client writes are denied by current rules. Some older services/tests still use them; trace active call sites rather than copying a legacy pattern.

## Known gotchas and caveats

| Symptom | Likely cause and next action |
|---|---|
| Flag has no effect or no local endpoint log appears | Emulator implementation is absent, the flag was omitted, or the app was only hot-reloaded. Check the prerequisite, stop the process, and relaunch with the flag before entering test data. |
| Connection refused / endless loading | Confirm emulator startup and function-loading logs, ports, and host selection. Android emulator uses `10.0.2.2`, not its own loopback. Check firewall/local-network permission for physical devices. |
| Blank app with initialization error | Read the Flutter console. Invalid emulator host or profile/release emulator mode stops startup; desktop Firebase options are not configured. |
| CLI cannot start Firestore | Check `java -version`, `JAVA_HOME`, and whether port 8080 is already in use. Install a supported JDK; do not change ports without updating client routing too. |
| Function codebase fails to load | Confirm Node 22, both npm installs, active Python 3.10 `venv`, installed requirements, and NLP models/corpora. A ready UI does not mean functions loaded. |
| Python dependency or model download fails | Check the pinned requirement named in the error, Python version, network access, and platform wheel support. Report the failing command; do not substitute versions without review. |
| Account exists but profile is missing | Inspect the local `addDefaultClaim` function logs; verify Auth and Functions use the same project ID. Fix provisioning before testing onboarding. |
| `permission-denied` when adding a child | Check the local profile's active status, parent role, `surveyCompleted`, and the child's ownership fields. Do not weaken rules to get past a fixture error. |
| Verification email/SMS never arrives | Expected locally: inspect emulator output for links/codes. No real message is sent. |
| Survey opens a real website | Qualtrics is not emulated. Use the local synthetic-profile fixture shortcut above; do not submit fake study responses. |
| iOS pods/build fail | Run `flutter pub get`, then `bundle install` and `bundle exec pod install` in `ios/`; use `.xcworkspace`, check iOS 15+ and signing, and inspect the first actual build error. |
| Flutter package solving fails | Confirm the reference SDK and the dependency constraints. The declared Dart minimum alone does not guarantee the package set works on that minimum. |
| Browser media/notification feature is unavailable | Native file storage and some plugins are platform-specific; the runtime web guard does not guarantee every native import builds on web. Prefer a mobile simulator for those flows. |
| Data disappears after backend restart | Emulator state was not exported/imported. Rebuild synthetic fixtures; do not recover from production data. |
| A failed write appears successful in the UI | Firestore may be showing local queued state; inspect local server documents and request logs. Repository methods can also return `null`/`false` after logging an error. |

Additional caveats:

- Firestore rules are additive: a broad `allow write` includes deletion. A later `allow delete: if false` does not override another grant. Check effective permissions rather than relying on comments or assuming all deletes are blocked.
- Local media is not synchronized through the emulators. Clearing app storage or changing devices can remove it.
- Generated mocks, plugin registrations, platform files, Python environments, and corpus downloads can produce unrelated changes. Inspect `git status` before committing.
- The researcher dashboard, store deployment, real notification delivery, and production account handoff are separate workflows.

## Coding and style standards

- Follow `package:flutter_lints/flutter.yaml` through `analysis_options.yaml`. Use `UpperCamelCase` for types, `lowerCamelCase` for members, and `snake_case.dart` for files.
- Run `dart format` on changed Dart files. Do not hand-edit generated plugin registrations, generated Firebase options, or generated mocks to change behavior.
- Keep UI concerns in pages/shared widgets, domain operations in services, and common Firestore access in repositories. Prefer constructor injection so tests can supply fake repositories and Auth mocks.
- Use `ChangeNotifier` for observable state and `Provider` for service injection; unregister listeners/cancel subscriptions in `dispose`.
- Await asynchronous work, show loading/error states, and check widget mounting before using a context after an async gap. Do not treat a nullable repository result as successful persistence.
- Preserve existing collection/field spelling. Coordinate schema changes across models, queries, rules, functions, and fixtures; plan migration compatibility explicitly.
- Enforce authorization in callable functions and rules, not just by hiding UI controls. Add ownership and cross-user-denial checks for sensitive changes.
- Log actionable diagnostics, but never passwords, tokens, private media, or identifying research data. Use synthetic data in tests and screenshots.
- JavaScript functions use the repository's Google ESLint configuration. Run `npm run lint` from `firebase-project/functions/` after backend JavaScript changes.
- Include focused regression tests with behavior changes and review the complete diff for unrelated generated files.

Before opening a pull request, run from `baby_words_tracker/`:

```bash
# Replace the example paths with the Dart files you changed.
dart format lib/path_to_changed_file.dart test/path_to_changed_test.dart
flutter analyze --no-fatal-warnings --no-fatal-infos
flutter test
```

The current CI workflow treats analyzer errors as blocking but reports warnings/info without failing. Plain `flutter analyze` remains useful to see all findings. Do not claim a warning-free baseline: the last checked workspace reported 70 warning/info findings. Avoid introducing new findings even when CI permits existing ones.

## Running tests locally

### Automated tests — no running backend required

From `baby_words_tracker/`:

```bash
flutter pub get
flutter test
flutter test test/models/
flutter test test/services/
flutter test test/utils/
flutter test test/widgets/
flutter test test/config/
flutter test test/integration/firestore_integration_test.dart
flutter test --coverage
```

A passing invocation exits with code 0 and prints `All tests passed!`. Coverage output is written to `coverage/lcov.info`.

Tests use `fake_cloud_firestore` for in-memory data and Mockito-generated Auth mocks, with shared fixtures in `test/test_helpers/`. Despite its directory/name, `test/integration/firestore_integration_test.dart` uses `flutter_test` and fake Firestore: it is **not** a device test or real emulator integration test. The `integration_test` dependency is declared, but that does not make these tests end-to-end tests.

With emulator-support changes present, verify both compile-time configurations:

```bash
flutter test test/config/firebase_emulator_config_test.dart
flutter test test/config/firebase_emulator_config_test.dart \
  --dart-define=USE_FIREBASE_EMULATORS=true \
  --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.5
```

These tests use recording SDK doubles; they check routing arguments, host selection, build-mode guard, error propagation, and cache policy. The example host need not be reachable because these are configuration tests, not network calls.

For a new service test, inject `MockFirestoreRepository` backed by `FakeFirebaseFirestore`, perform the operation, and assert the document/result. Reset mocks and isolate fixtures in `setUp`/`tearDown`. Add model serialization and widget-interaction tests alongside changes.

To add generated mocks, update `test/test_helpers/firebase_mocks.dart` and run:

```bash
dart run build_runner build
```

### Emulator-backed manual verification

With the backend and flagged client running as described above:

1. Complete the first-run synthetic-parent check and confirm child/word data in Emulator UI.
2. Create another synthetic parent and verify it cannot access the first parent's child.
3. Share the child, accept with the second parent, and confirm the callable-function logs and updated relationship documents.
4. Exercise phrase logging, analytics, and local media on a supported mobile device/simulator.
5. Stop the backend and attempt another operation. Confirm it does not reach production; a locally queued Firestore write is not a server-side success.

**Pass criteria:** expected changes exist in the local backend, unauthorized operations are denied, and there is no production fallback. Record the platform, SDK/CLI versions, logs, and failure details when a step does not pass.

### Verification limits

The emulator-support implementation passed 176 automated tests, including 15 new configuration tests; the configuration tests also passed with the emulator defines enabled. Those results establish local test behavior only. Firebase CLI and Java were unavailable during that implementation, so the complete emulator/device workflow has **not** been validated on the author's machine. Installing tools and writing launch instructions is not evidence that provisioning, sharing, or NLP processing works end to end.

Fake-backed tests do not enforce the deployed rules or prove real Auth/Functions behavior. Emulators also differ from production in indexes, quotas, IAM, and some authentication flows. Real device permissions, production security configuration, external survey behavior, notification delivery, and store builds require separate checks before release.
