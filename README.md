# Baby Words Tracker
Baby Words Tracker is a app to assist in child speech development research for The University of Alabama's Literacy Education & Cognitive Science Lab (LECS). The app will allow parents to upload videos of their child's speech, input words their child learns, and get basic analytics from this data. The data for each family is avaliable to researchers in LESC as part of thier own going study. The project is being completed as part of The University of Alabama's CS495 Capstone Computing course. 

# Project Website
As part of the requirments for CS495, a website was created to tack the progress of this project. The `docs/` folder contains the project website and handoff documentation. The website gives a general overview of the project, a breakdown of the goals and achievements of each sprint, and brief background information on each team member.

https://baby-words-tracker.github.io/Baby_Words/index.html

# The App
WordBuds is designed to work on iOS and Android using the Flutter framework. 

For local development, run the Firebase emulator backend, then launch the app from `Baby_Words/baby_words_tracker/` with:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

Follow the [Developer Guide](docs/dev-docs/developer-guide.md) for prerequisites, emulator-support availability, backend setup, and verification. The emulator implementation must be present in your checkout; without it, the flag has no effect. Omitting the flag uses the existing live Firebase configuration.

If you don't have flutter installed on you machine, follow the steps found here: https://docs.flutter.dev/get-started/install before trying to test this project.

# The Admin Dashboard
The admin and researcher dashboard now lives in its own repository:

https://github.com/Baby-Words-Tracker/Baby-Words-Researcher-Dashboard

The deployed dashboard can be accessed on any web browser using

http://wordbuds.info:8080

# User Guide and FAQ
## Video Guide
A video can be found at the URL: https://drive.google.com/file/d/1m3LPCMKB9riD5N75xU4IXlMIt3hX7xg5/view?usp=sharing

## Written Docs
A user guide can be found in the repo under `dev-docs/User Guide.pdf`

A FAQ can be found in the repo under `dev-docs/WordBudsFAQ.pdf`

# Developer Docs
A single developer guide covering project setup, required software, environment configuration, architecture, coding standards, known caveats, and local testing is available at [`docs/dev-docs/developer-guide.md`](docs/dev-docs/developer-guide.md).

# Demo

Here is a short video walk through the app's current features: [Demo](https://youtu.be/lNedT3shsYY)
