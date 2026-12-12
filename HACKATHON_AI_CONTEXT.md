# Hackathon Project Context for a Future AI Assistant

You are continuing work in an existing Flutter project. Read the actual source
before changing it and use the problem statement I provide next as the source of
truth:

> **Tomorrow's hackathon problem statement:** [PASTE THE EXACT STATEMENT HERE]

This project was created ahead of the event as a working starter so we can build
quickly. The current app is a Firebase AI chat prototype, not necessarily the
final product. Adapt it to the problem statement instead of assuming the
chatbot itself must remain the product. Do not re-scaffold or replace the
project unless the requirements genuinely call for it. First identify what can
be reused, then implement the smallest complete solution that addresses the
statement. Ask me when a major product or data-handling decision is ambiguous.

## Project snapshot

- Flutter/Dart app, package name `cite_hackathon`; Dart constraint is `^3.13.7`.
- The current app is a single-screen, multimodal AI chat prototype using Firebase
  AI Logic and GetX.
- Android and iOS Firebase options are configured. The generated Firebase
  options do not configure web, Windows, Linux, or macOS; those platforms
  currently throw `UnsupportedError`.
- There is no user-authentication flow, custom backend, Firestore database, or
  cloud chat-history sync. Chat history is stored locally on the device.
- The project root in this environment may not be a Git repository. Check before
  relying on Git status or Git-based workflows.

## Stack and dependencies

Declared in `pubspec.yaml`:

- `firebase_core` and `firebase_app_check` for Firebase initialization and App
  Check.
- `firebase_ai` for Gemini generation through `FirebaseAI.googleAI()`.
- `get` for dependency injection, routing, and observable state.
- `image_picker` for taking or selecting images.
- `record` for recording voice input.
- `path_provider` for temporary files and the persistent local chat log.
- Flutter Material 3 for the UI.

Use the existing dependencies and patterns before proposing new packages.
`analysis_options.yaml` includes `flutter_lints`.

## Architecture and important files

- `lib/main.dart`: initializes Flutter, Firebase Core, and Firebase App Check,
  then launches `GetMaterialApp`.
- `lib/core/routes/app_routes.dart` and `app_pages.dart`: GetX route constants
  and route configuration. The only route is `/chat`.
- `lib/view_models/chat_binding.dart`: lazily registers the AI service,
  repositories, and chat view model with GetX.
- `lib/core/constants/ai_constants.dart`: configured model priority, labels,
  output-token limit, conversation-history limits, and request timeouts.
- `lib/data/models/chat_message_model.dart`: UI/chat-message model, including
  media flags, error state, timestamp, model name, failover flag, token count,
  and response duration. It also serializes text/history metadata to JSON.
- `lib/data/models/chat_turn.dart`: text-only user/assistant pair used to restore
  model context.
- `lib/data/services/firebase_ai_service.dart`: Firebase AI SDK integration,
  model cache, prompt construction, model selection/failover, streaming,
  multimodal calls, response metrics, and in-memory model history.
- `lib/data/repositories/chat_repository.dart`: passes chat requests and history
  operations between the view model and AI service.
- `lib/data/repositories/chat_history_repository.dart`: reads, writes, and
  clears `chat_history.json` in the app's documents directory.
- `lib/view_models/chat_view_model.dart`: GetX state and application logic for
  chat, chat-history loading, model selection, streaming, voice recording,
  image picking, persistence, and scrolling.
- `lib/views/chat/chat_view.dart`: chat screen, model picker, image-source sheet,
  recording/composer controls, progress states, and message list.
- `lib/views/chat/widgets/chat_bubble.dart`: renders user/assistant/error
  messages, image previews, voice labels, and AI response metadata.
- `lib/firebase_options.dart`: FlutterFire-generated Firebase configuration.
  Do not copy its values into prompts, logs, or new source files.

The intended direction is MVVM: keep widgets focused on display and user
actions, put screen state/coordination in `ChatViewModel`, keep persistence and
AI SDK calls in the data layer, and use the existing models to pass structured
data. Register new dependencies in `ChatBinding`.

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
  200-token output cap.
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

Useful checks:

```shell
flutter analyze
flutter test
```

There is currently one focused test at
`test/data/models/chat_message_model_test.dart`, covering serialization of chat
messages and response metadata. Recent targeted analysis and that test have
passed. There are no comprehensive widget tests, repository tests, or live
Firebase integration tests, so do not claim a live model call was validated
unless you actually run one on a configured device.

## How to build the hackathon solution on top

1. Translate the exact problem statement into the primary user, user goal,
   critical workflow, and demo success criteria. Do not assume the current
   chatbot UI is the right final interface.
2. Keep the existing app entry point, Firebase initialization, routing, and
   GetX binding if they still fit. Add screens/routes only when the workflow
   requires them.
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
8. Add a few focused tests for new behavior, run formatter/analyzer/tests, and
   try the actual mobile workflow when Firebase/device access is available.
9. Make surgical changes and avoid unrelated refactors. Do not overwrite
   existing local Firebase configuration or secrets.
