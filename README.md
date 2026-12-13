# Tawaq3

Tawaq3 is a Flutter football match predictor with match selection, analysis,
prediction loading/result/failure, and empty-data states.

## Run

```shell
flutter pub get
flutter run
```

The target screens use the Figma Barlow Condensed and Inter fonts. Their
open-font licenses are included beside the bundled files in `assets/fonts/`.

## Backend configuration

The app uses built-in mock data by default, including a searchable 20-team
picker, match history, statistics, head-to-head states, and predictions. The
mock head-to-head dataset includes full, limited, and no-meeting examples. To
connect a compatible backend or
Postman Mock Server, disable mock mode and provide its base URL:

```shell
flutter run \
  --dart-define=USE_MOCK_DATA=false \
  --dart-define=API_BASE_URL=https://your-real-mock-id.mock.pstmn.io
```

See [docs/api-contract.md](docs/api-contract.md) for the routes and payloads.
Use the real Postman Mock Server URL instead of the example above. When the
backend is ready, keep `USE_MOCK_DATA=false` and replace `API_BASE_URL` with
the backend origin.

## Verification

```shell
flutter analyze
flutter test
```
