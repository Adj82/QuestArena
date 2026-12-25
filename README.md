<img src="assets/images/app_icon.png" width="88" alt="QuestArena app icon">

# QuestArena

A real-time quiz battle game built with Flutter and Firebase. Two players get the same questions at the same time, faster correct answers score more, and every ranked win moves you up the ladder.

**Play it: [questarena.vercel.app](https://questarena.vercel.app/)**

<p>
  <img src="docs/battle.png" width="240" alt="Battle hub with ranked match, private duel, practice and guilds">
  <img src="docs/game.png" width="240" alt="A practice question with four answers and a timer bar">
  <img src="docs/ranks.png" width="240" alt="Global leaderboard">
</p>

*Screens show sample players.*

## What you can do

- **Ranked match:** get matched with another player for a live quiz.
- **Private duel:** share a six-character room code and play a friend.
- **Practice:** pick a category and difficulty and play a bot. If the question service cannot be reached, it uses built-in questions.
- **Arena Breaker:** a tied match is settled by one extra question.
- **Guilds:** team up and battle other guilds.
- **Daily quests:** a new challenge each day, with a Sunday special.
- **Progress:** levels, ranks from Bronze to Legend, achievements, streaks, and avatars and borders to unlock.

Questions come from the [Open Trivia Database](https://opentdb.com/).

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable).

```bash
flutter pub get
flutter run -d chrome   # or an Android phone or emulator
flutter test
```

The app talks to the Firebase project set in `lib/firebase_options.dart`. To use your own, run `flutterfire configure`.

## How the code is organised

| Folder | What is inside |
| --- | --- |
| `lib/core` | Colours, text styles, levels, ranks and small helpers |
| `lib/data` | Models, repositories (Firestore) and services |
| `lib/providers` | Riverpod providers that connect data to screens |
| `lib/features/practice` | Practice mode: setup, bot and game |
| `lib/ui` | Screens and shared widgets |
| `functions` | Cloud Functions for rooms and match results |
| `test` | Tests for ranks, levels, practice mode and helpers |

## Publishing

Every push to `master` is built and published by Vercel, using the build script in `package.json`. `vercel.json` sends every address to the app, so refreshing a page works.

## Made by

Built as a team project in Adhiraj Jain's Flutter cohort by Adhiraj Jain, Mayank Jaiswal, Srish33, Tanisha, smarta and suhani2810.
