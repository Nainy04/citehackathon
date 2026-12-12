# Hackathon Project Context (Shared Team File)

You are continuing work in an existing Flutter project built by a team of two
people working in parallel. Read the actual source before changing it and use
the problem statement below as the source of truth:

> **Hackathon problem statement:** # **BEAT THE SCROLL**

## **Mobile Application Development Competition — CITE 2026**

**Development Time:** 3 hours\
**Team Size:** Individual or 3 members\
**Briefing Begins:** 9:30 AM\
**Development Begins:** 10:00 AM

## **1. Problem Statement**

Students can lose valuable study time to social media and other digital distractions. They may also find it difficult to identify nearby places where they can study comfortably.

Your challenge is to build **BEAT THE SCROLL**, a practical mobile app that supports focused study, tracks progress and rewards consistency, and helps students discover suitable nearby study locations.

## **2. Core Application Requirements**

### **2.1. User Accounts**

Provide Firebase Authentication registration, login, and logout. Keep each user's sessions, progress, favourites and reviews associated with their account.

### **2.2. Focus Timer and Progress**

Let users choose a study duration (for example, 25, 45 or 60 minutes). Implement start, pause, resume and completion.

Save completed sessions to Firebase or another database and show daily study time, completed sessions and progress towards a daily goal.

### **2.3. Rewards and Motivation**

Award points when a session is completed. Include at least one motivational feature, such as badges, a study streak or a daily challenge.

### **2.4. Nearby Study Places**

Request location permission and obtain the device's current coordinates. Use any approved Places API to retrieve nearby libraries, study centres and suitable cafes.

Send coordinates and a category in the API request, parse the JSON response, and display place names, addresses and available details.

Calculate distance using the Haversine formula or an equivalent location utility that shows distances and sorts results by proximity.

Provide search and category filters.

### **2.5. Favourites and Reviews**

Allow users to save and remove favourite places. Let users submit a rating and review for a place, validate required fields, and store/retrieve favourites and reviews using Firebase or any database so they remain available after the user signs in again.

### **2.6. Reliability and Error Handling**

Show clear loading and feedback states. Handle denied or disabled location permission, unavailable internet, API failures, empty search results, and missing or invalid review information without crashing.

## **3. Suggested Application Screens**

- Login/Registration
- Home dashboard
- Focus timer
- Progress and rewards
- Nearby places (list or map)
- Place details (distance, favourite, ratings and reviews)
- My Favourites
- An admin/review-management screen is optional.

## **4. Technology Requirements**

Suggested mobile technologies: Flutter, React Native, Kotlin or Swift. Firebase or any database is required for authentication and database storage.

Use an approved Places API and suitable location/map libraries.

The app must demonstrate working functionality; static mock-up screens alone are not sufficient.

Keep API keys and Firebase credentials appropriately protected.

## **5. Implementation Guidelines**

- Start from an empty project.
- Maintain separation between screens, logic and data.
- Use proper naming, state management and error handling.
- Implement Firebase security rules.
- Handle asynchronous operations properly.

## **6. User Stories and Expected Demonstration**

- As a student, I can set a study goal and run a focus timer to structure my study time.
- As a student, I can see completed sessions, study time and earned points to monitor my progress.
- As a student, I can find nearby study-friendly places and compare their details and distances.
- As a student, I can save favourite places and access them in a later session.
- As a student, I can rate and review a place to help other students choose where to study.
- As a user, I receive helpful messages when GPS, internet or the Places API is unavailable.

## **7. Optional Features**

Offline access to saved places, a real-time leaderboard, push notifications, geofencing, advanced session validation or productivity analytics may be added if time permits.

Core requirements should be prioritized first.

## **8. Competition Rules and Scope**

- AI tools are allowed, but every team member must understand and explain their code.
- Start from an empty project; copied or previously developed projects are not allowed.
- Prevent repeated XP rewards, clock manipulation, app-switching misuse, app restart issues and multiple-device cheating.
- Every team member must actively contribute to the development and be able to explain their work.
- Submit all required files on time. Plagiarism, copied work or breaking competition rules may lead to disqualification.

## **9. Competition Schedule**

| Time             | Duration      | Activity                                              |
| ---------------- | ------------- | ----------------------------------------------------- |
| 09:30 – 10:00 AM | 30 minutes    | Opening, welcome, competition rules and task briefing |
| 10:00 – 1:00 PM  | 03 hours      | Application development                               |
| 01:00 – 01:20 PM | 20 minutes    | Testing, debugging and final submission               |
| 01:20 – 02:40 PM | 01 hr. 20 min | Application demonstrations and judging                |
| 02:40 PM         | —             | Event conclusion                                      |

## **10. Submission Requirements**

At the end of the competition, each participant/team must submit:

1. Complete source code.
2. GitHub repository link.
3. Working APK or application build.
4. Screenshots of the implemented application.

Be prepared to demonstrate the function BEAT THE SCROLL application and explain the main features.

# **GOOD LUCK!**

Stay creative, stay focused, and make the most of this opportunity. Happy coding ☺

BEAT THE SCROLL | Mobile Application Development Competition | CITE 2026

**AI assistants: your role file decides which files you may edit, and it
overrides anything in this file:**

- Working for **Person A (Logic)** → follow `ai_person_a_logic.md`
- Working for **Person B (UI)** → follow `ai_person_b_ui.md`

If you were not given a role file, ask the user whether they are Person A or
Person B **before editing anything**.

This project was created ahead of the event as a working starter so we can build
quickly. The current app is a Firebase AI chat prototype, not necessarily the
final product. Adapt it to the problem statement instead of assuming the
chatbot itself must remain the product. Do not re-scaffold or replace the
project unless the requirements genuinely call for it. First identify what can
be reused, then implement the smallest complete solution that addresses the
statement. Ask me when a major product or data-handling decision is ambiguous.

---

## Team workflow (two people, 3 hours)

The goal: both people work at the same time, see each other's changes every
~30 minutes, and **never edit the same file**. Every file has exactly one owner.

| Person | Role | Role file |
|---|---|---|
| Person A | Logic: models, Firebase AI, repositories, view models, routes, bindings, packages, platform setup, tests | `ai_person_a_logic.md` |
| Person B | UI: every screen and widget the user sees | `ai_person_b_ui.md` |

### File ownership

| Path | Owner |
|---|---|
| `lib/views/**` (all screens and widgets, including `lib/views/chat/`) | **B** |
| `assets/**` (image and icon files) | **B** (A registers them in `pubspec.yaml`) |
| `test/views/**` (widget tests) | **B** |
| `lib/data/**` (models, services, repositories) | **A** |
| `lib/view_models/**` (view models and bindings) | **A** |
| `lib/core/**` (routes, `app_pages.dart`, constants) | **A** |
| `lib/main.dart` | **A** |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` | **A** |
| `android/**`, `ios/**` (permissions, platform setup) | **A** |
| `test/**` except `test/views/**` | **A** |
| `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `dart_defines.json`, `dart_defines.example.json` | **Nobody**: never edit |
| `ai.md`, `ai_person_a_logic.md`, `ai_person_b_ui.md` | **Nobody** during the hackathon (A only pastes the problem statement and fills in the Agreed plan below during the skeleton phase) |

**One exception:** during the skeleton phase (first 20 minutes), Person A creates
empty placeholder screens in `lib/views/`. They belong to Person B as soon as
the skeleton commit is on `main`.

### The contract between A and B

- The public fields and methods of the view models (`lib/view_models/`) and the
  models (`lib/data/models/`) are the **contract**.
- Person A writes the contract. Person B only reads it and builds screens on it.
- Person A may **add** to the contract at any time. Renaming, removing or
  changing the type of anything B already uses needs B's agreement first.
- If B needs something new (a field, a list, a method), B sends a REQUEST to A.
  B never adds it themselves and never copies logic into the UI to work around it.

### Fake data mode

Until the real AI path works, B runs the app with fake data:

```shell
flutter run --dart-define=FAKE_DATA=true                            # fake success
flutter run --dart-define=FAKE_DATA=true --dart-define=FAKE_ERROR=true  # fake error
```

Add `--dart-define-from-file=dart_defines.json` too if the team uses it. Fake
mode is opt-in only. It must never switch on automatically when a real call
fails.

### Git rules

- Private GitHub repo (it contains Firebase config). Branches: `main`,
  `a-logic` (Person A), `b-ui` (Person B).
- The only commit made directly on `main` is Person A's skeleton commit.
- After that, each person commits on their own branch and merges into `main`
  through a GitHub pull request about every 30 minutes, then the other person
  runs `git pull origin main`.
- Never merge code that fails `flutter analyze`.
- Before committing, run `git status`. Only your own paths may appear. Undo
  anything else with `git restore <file>`.
- If a merge conflict appears anyway, stop. The owner of that file resolves it.
- Never format or "fix" the whole project (`dart format .`, `dart fix --apply`).
  Format only your own folders.

### Timeline

| Time | Person A | Person B |
|---|---|---|
| 0:00–0:20 | Together: read the statement and fill in the Agreed plan below. Then A writes the skeleton and pushes it to `main` | Together: Agreed plan. Then B sketches screen layouts, collects assets and watches the skeleton |
| 0:20–1:40 | Real AI + data behind the same method names; answers B's requests fast | Builds every screen on fake data |
| ~0:50 and ~1:20 | Merge to `main`, pull partner's work | Merge to `main`, pull partner's work |
| 1:40–2:15 | Integration: run without fake data on a real phone, fix data/AI bugs | Fix UI problems that show up with real data |
| 2:15 | **Feature freeze**: bug fixes and polish only | **Feature freeze** |
| 2:40–3:00 | Full demo run + backup screen recording on a real phone | Pitch / slides, demo script |

### Before the event (checklist)

- [ ] `git init`, push to a **private** GitHub repo, both people clone it
- [ ] `dart_defines.json` is in `.gitignore`; share it privately if needed
- [ ] Both people use the same Flutter version (`flutter --version`)
- [ ] Both devices get one successful AI reply (register each device's App
      Check debug token in Firebase console → App Check → Manage debug tokens)
- [ ] Model IDs in `AiConstants.modelPriority` are enabled in the Firebase project
- [ ] Hackathon rules allow starter code prepared before the event

---

## Agreed plan (fill in during the first 20 minutes)

- **Primary user:** A university/college student who loses study time to
  social media and needs a quiet place to study.
- **User goal:** Study in focused blocks without scrolling, see progress and
  rewards, and find a good study place nearby.
- **Main workflow (3–5 steps):**
  1. Register / log in (Firebase Auth, email + password).
  2. Pick 25 / 45 / 60 min and start the focus timer (pause / resume;
     leaving the app pauses it automatically).
  3. Session completes → points, streak, badges, daily-goal progress
     (verified by server time; points only once).
  4. Find nearby libraries / cafes / study centres (GPS + Geoapify), as a
     list or a map, nearest first, with search and category filters.
  5. Open a place → favourite it, rate and review it; favourites and reviews
     are still there after logging in again.
- **Demo success criteria:** On a real phone: register → 1-minute demo
  session (`DEMO_MODE=true`) → points/streak/badge update → leaving the app
  pauses the timer → nearby places list + map sorted by distance → favourite
  and review a place → log out and in, data still there → GPS off / airplane
  mode / denied permission show clear messages → AI coach tip on dashboard.
- **Data:** Cloud (Cloud Firestore) per account: profile + stats
  (`users/{uid}`), sessions (`users/{uid}/sessions`), favourites
  (`users/{uid}/favourites`). Reviews are shared per place
  (`places/{placeId}/reviews/{uid}`). Everything survives restart and
  reinstall. Local only: a random device id file. No media is stored.
  Security rules: `firestore.rules` (published in the Firebase console).

| Screen | Route constant | View file (owner B) | ViewModel file (owner A) | Binding file (owner A) |
|---|---|---|---|---|
| Login / Register | `AppRoutes.auth` | `lib/views/auth/auth_view.dart` | `lib/view_models/auth_view_model.dart` | `lib/view_models/auth_binding.dart` |
| Home dashboard (+ AI coach tip) | `AppRoutes.home` | `lib/views/home/home_view.dart` | `lib/view_models/home_view_model.dart` | `lib/view_models/home_binding.dart` |
| Focus timer | `AppRoutes.timer` | `lib/views/timer/timer_view.dart` | `lib/view_models/timer_view_model.dart` | `lib/view_models/timer_binding.dart` |
| Progress & rewards | `AppRoutes.progress` | `lib/views/progress/progress_view.dart` | `lib/view_models/progress_view_model.dart` | `lib/view_models/progress_binding.dart` |
| Nearby places (list + map toggle) | `AppRoutes.places` | `lib/views/places/places_view.dart` | `lib/view_models/places_view_model.dart` | `lib/view_models/places_binding.dart` |
| Place details (distance, favourite, reviews) | `AppRoutes.placeDetails` | `lib/views/place_details/place_details_view.dart` | `lib/view_models/place_details_view_model.dart` | `lib/view_models/place_details_binding.dart` |
| My favourites | `AppRoutes.favourites` | `lib/views/favourites/favourites_view.dart` | `lib/view_models/favourites_view_model.dart` | `lib/view_models/favourites_binding.dart` |

Notes for Person B:
- Services and repositories are registered once in
  `lib/view_models/app_binding.dart`; each screen binding only adds its view
  model. Navigation helpers are on the view models (`HomeViewModel.openTimer()`,
  `PlacesViewModel.openPlace(place)`, ...).
- Map: `flutter_map` + `latlong2` are installed. Use
  `TileLayer(urlTemplate: AppConstants.mapTileUrlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName)`, centre on
  `PlacesViewModel.userLatitude/userLongitude`, one marker per
  `place.latitude/longitude`.
- Icons: models expose `iconName` strings (e.g. `local_library`); map them to
  `Icons.*` in the UI.
- One-off feedback (`message`, `info`) is meant for a SnackBar; set it back to
  `null` after showing it.
- Run: `flutter run --dart-define-from-file=dart_defines.json` (real) or add
  `--dart-define=FAKE_DATA=true` (fake), `--dart-define=FAKE_ERROR=true`
  (fake errors), `--dart-define=DEMO_MODE=true` (adds a 1-minute session).

---

## Project snapshot

- Flutter/Dart app, package name `cite_hackathon`; Dart constraint is `^3.13.7`.
- The current app is a single-screen, multimodal AI chat prototype using Firebase
  AI Logic and GetX.
- Android and iOS Firebase options are configured. The generated Firebase
  options do not configure web, Windows, Linux, or macOS; those platforms
  currently throw `UnsupportedError`.
- There is no user-authentication flow, custom backend, Firestore database, or
  cloud chat-history sync. Chat history is stored locally on the device.
- The team uses a private GitHub repo with branches `main`, `a-logic` and
  `b-ui` (see Git rules above). Run `git status` before every commit.

## Stack and dependencies

Declared in `pubspec.yaml` (owner: A):

- `firebase_core` and `firebase_app_check` for Firebase initialization and App
  Check.
- `firebase_ai` for Gemini generation through `FirebaseAI.googleAI()`.
- `get` for dependency injection, routing, and observable state.
- `image_picker` for taking or selecting images.
- `record` for recording voice input.
- `path_provider` for temporary files and the persistent local chat log.
- Flutter Material 3 for the UI.

Use the existing dependencies and patterns before proposing new packages. Only
Person A adds packages, preferably all of them in the skeleton commit.
`analysis_options.yaml` includes `flutter_lints`.

## Architecture and important files

Owner shown in brackets.

- `lib/main.dart` **[A]**: initializes Flutter, Firebase Core, and Firebase App
  Check, then launches `GetMaterialApp`.
- `lib/core/routes/app_routes.dart` and `app_pages.dart` **[A]**: GetX route
  constants and route configuration. The only route is currently `/chat`.
- `lib/view_models/chat_binding.dart` **[A]**: lazily registers the AI service,
  repositories, and chat view model with GetX.
- `lib/core/constants/ai_constants.dart` **[A]**: configured model priority,
  labels, output-token limit, conversation-history limits, and request timeouts.
- `lib/data/models/chat_message_model.dart` **[A]**: UI/chat-message model,
  including media flags, error state, timestamp, model name, failover flag,
  token count, and response duration. It also serializes text/history metadata
  to JSON.
- `lib/data/models/chat_turn.dart` **[A]**: text-only user/assistant pair used
  to restore model context.
- `lib/data/services/firebase_ai_service.dart` **[A]**: Firebase AI SDK
  integration, model cache, prompt construction, model selection/failover,
  streaming, multimodal calls, response metrics, and in-memory model history.
- `lib/data/repositories/chat_repository.dart` **[A]**: passes chat requests and
  history operations between the view model and AI service.
- `lib/data/repositories/chat_history_repository.dart` **[A]**: reads, writes,
  and clears `chat_history.json` in the app's documents directory.
- `lib/view_models/chat_view_model.dart` **[A]**: GetX state and application
  logic for chat, chat-history loading, model selection, streaming, voice
  recording, image picking, persistence, and scrolling.
- `lib/views/chat/chat_view.dart` **[B]**: chat screen, model picker,
  image-source sheet, recording/composer controls, progress states, and message
  list.
- `lib/views/chat/widgets/chat_bubble.dart` **[B]**: renders
  user/assistant/error messages, image previews, voice labels, and AI response
  metadata.
- `lib/firebase_options.dart` **[nobody]**: FlutterFire-generated Firebase
  configuration. Do not copy its values into prompts, logs, or new source files.

The intended direction is MVVM: keep widgets focused on display and user
actions, put screen state/coordination in view models, keep persistence and AI
SDK calls in the data layer, and use the existing models to pass structured
data. Person A registers new dependencies in bindings under `lib/view_models/`.

Do not delete existing files during the hackathon. If the chat screen is not
needed, Person A simply stops routing to it.

## Current chat and AI behavior

### Models, selection, and failover

- The configured models are listed in `AiConstants.modelPriority`:
  `gemini-3.8-flash` and `gemini-4-hydrogen`.
- The chat app bar has a model-picker menu. It lists configured models; the
  selected model is attempted first for each request.
- If a non-timeout error occurs before any text has been emitted, the service
  may try the remaining configured model(s). A timeout does **not** trigger
  model switching. If text has already streamed, the service does not switch
  models, to avoid duplicating a partial answer.
- Selection is in memory and resets to the first configured model on app
  startup. Do not assume it is persisted.
- Confirm model identifiers are enabled and available in the Firebase project
  before depending on them for a demo.

### Text, image, and voice requests

- Text-only requests use `ChatSession.sendMessageStream` and appear as streamed
  text in the assistant bubble.
- Requests containing an image and/or audio use `ChatSession.sendMessage` and
  display the complete text response once received. The screen shows an
  appropriate processing indicator for voice or image requests.
- The service builds text-only prompts with `Content.text`; multimodal prompts
  use `Content.multi` with text and inline media parts.
- Image selection supports camera and gallery. Images are picked at a maximum
  width of 1024 pixels and quality 75; MIME type is inferred from the file
  extension.
- Voice recording uses `record` with WAV/PCM16, 16 kHz, mono. The recording is
  written to a temporary file, sent as `audio/wav`, and deleted after handling.
  Android declares `RECORD_AUDIO`; iOS has microphone/camera/photo-library usage
  descriptions in `Info.plist`.
- Image/audio bytes are not retained in the persistent chat log or in restored
  model history. Prior multimodal history is reduced to text parts before being
  reused for context.

### Response settings and metrics

- Generation uses a concise system instruction, low thinking level, and a
  200-token output cap. These were set for chat; structured outputs may need a
  higher cap (Person A).
- First-token, inter-chunk, and complete multimodal waits are each currently
  two minutes. These remain finite so hung calls eventually report an error.
- Successful assistant messages display Firebase's `usageMetadata.totalTokenCount`
  when supplied, elapsed request duration, the actual model name, and whether
  failover was used. Missing token metadata is shown as unavailable rather than
  estimated.
- Response duration includes the request/failover time measured by the service.

### Chat history and recall

- The complete text transcript is stored locally in
  `chat_history.json` under the application documents directory.
- Error bubbles and blank assistant placeholders are excluded from saved
  history. Image/audio bytes are not stored. Clearing chat deletes both the
  in-memory session and the local log.
- On startup, the full transcript is loaded into the UI, while the AI service
  restores only the latest 12 complete text turns for normal context.
- If a new prompt appears to ask about prior conversation, the view model
  searches older turns for matching terms and can add up to three older turns as
  extra context. This is lightweight lexical matching, not semantic/vector
  search or a guaranteed long-term memory system.
- Local history is plain JSON in app-private storage, not encrypted and not
  synced to another device.

## Firebase and platform setup

- Firebase is initialized in `main.dart` using the generated
  `DefaultFirebaseOptions.currentPlatform`.
- App Check is activated in `main.dart` with Android and Apple reCAPTCHA
  providers.
- `AiConstants.appCheckDebugToken` and `dart_defines.example.json` document an
  optional `APP_CHECK_DEBUG_TOKEN` define. Verify whether it is actually wired
  into the current App Check setup before relying on it; never expose or paste
  the real `dart_defines.json` or any debug token.
- Firebase configuration files exist for Android/iOS. Treat project
  configuration as environment-specific; do not overwrite or publish secrets
  while making product changes.
- For mobile builds, Firebase AI Logic must be enabled/configured for the
  project, and the target device/platform must have valid Firebase setup.

## Build, run, and validation

From the project root:

```shell
flutter pub get
flutter run
```

Use a configured Android or iOS target. Firebase options for web and desktop are
not currently configured.

Useful checks (format only your own folders, see your role file):

```shell
flutter analyze
flutter test
```

There is currently one focused test at
`test/data/models/chat_message_model_test.dart`, covering serialization of chat
messages and response metadata. There are no comprehensive widget tests,
repository tests, or live Firebase integration tests, so do not claim a live
model call was validated unless you actually run one on a configured device.

## How to build the hackathon solution on top

1. Translate the exact problem statement into the primary user, user goal,
   critical workflow, and demo success criteria (fill in the Agreed plan). Do
   not assume the current chatbot UI is the right final interface.
2. Keep the existing app entry point, Firebase initialization, routing, and
   GetX binding if they still fit. Person A adds routes and bindings; Person B
   builds the screens.
3. Keep view widgets presentational. Put observable state and interaction
   coordination in a view model, use repositories for data access, and put
   Firebase/model SDK calls in services.
4. If the new product needs structured records, add typed models and repository
   methods instead of encoding application state in chat strings.
5. Decide explicitly whether data is local-only or cloud-synced, what must
   survive app restart, and whether media itself should be retained. Do not
   silently upload the local chat log or add a new backend.
6. Preserve error visibility and loading states. Keep request timeouts finite;
   distinguish timeout errors from other failures and avoid silent,
   success-shaped fallbacks.
7. Reuse image/voice capabilities only if relevant. Keep all newly needed
   permissions and platform descriptions aligned with the feature.
8. Add a few focused tests for new behavior, run the formatter on your own
   folders, the analyzer and the tests, and try the actual mobile workflow when
   Firebase/device access is available.
9. Make surgical changes and avoid unrelated refactors. Do not overwrite
   existing local Firebase configuration or secrets. **Never edit a file you
   don't own.**
