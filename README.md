# Dishly AI

**Your next meal, intelligently chosen.**

A food discovery app that reads a diner's taste profile and plates a personalised
menu. Built with Flutter, Gemini, and a curated fallback kitchen that keeps the
product working with no API key and no network.

## Run it

```bash
cp .env.example .env   # required — .env is git-ignored and bundled as an asset
flutter pub get
flutter run
```

The `.env` copy is not optional: `.env` is declared as a Flutter asset, so the
build fails without it. Leave `GEMINI_API_KEY` empty and the app is still fully
functional — it serves recommendations from the curated library.

### Optional: live AI

Paste a free key from <https://aistudio.google.com/apikey> into `.env`:

```
GEMINI_API_KEY=your_key_here
```

With a key set, recommendations are generated live by Gemini against a structured
response schema, and each card carries an AI badge. The key is read from `.env`
or from `--dart-define=GEMINI_API_KEY=...`; `.env` is git-ignored and nothing is
hardcoded.

The model defaults to `gemini-3.1-flash-lite` and can be overridden with
`GEMINI_MODEL` in `.env` — free-tier latency varies, so if generation feels slow
or the default is ever retired, switch models without touching the code. Requests
run with a low thinking level, a 40s budget, and one retry on a transient 5xx;
anything beyond that falls through to the curated library.

## The flow

Welcome → five-step taste questionnaire → AI generation → personalised menu →
dish detail → *Surprise me* regeneration (no need to answer the questions again).

## Architecture

```
lib/
  core/            theme, config, shared widgets
  features/
    onboarding/    questionnaire model, screens, persisted taste profile
    recommendations/
      data/        curated dish catalog + local photography library
      models/      FoodRecommendation
      services/    AiService, GeminiAiService, curated engine, orchestrator
      state/       RecommendationsController
    food_details/  detail screen
```

`FoodRecommendationService` is the single entry point for the UI: it tries the
model, and on a missing key, timeout, HTTP error, or malformed JSON it falls back
to `CuratedRecommendationEngine`, which scores the local catalog against the same
profile. The user always gets a menu; a notice explains when the AI was skipped.

State is `ChangeNotifier` + `provider`. The taste profile persists through
`shared_preferences`.

## Imagery

All food photography is bundled in `assets/images/` — the recommendation flow
never fetches an image over the network. Every catalog dish maps to a local
asset, and a dish invented by the model resolves to the closest plate by name
overlap, then by cuisine and category keywords, so an AI result always arrives
with a real photograph.

## Tests

```bash
flutter test
```

Covers the curated engine's personalisation and dietary rules, the AI fallback
path, the local image mapping, and a widget test that walks the full journey from
welcome through onboarding, recommendations, detail, and regeneration.
