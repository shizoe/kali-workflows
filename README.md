# Reusable Android CI & Google Play Workflows

Generic, artifact-free GitHub Actions workflows for Android Gradle builds, GitHub Releases, and keyless Google Play uploads via Workload Identity Federation.

## `android-play.yml`

- **Branch & PR builds:** Runs `:app:assembleDebug` (and `:app:testDebugUnitTest` when `run_unit_tests` is `true`).
- **Default-branch pushes:** Also builds signed release AAB/APK when signing secrets are configured.
- **Tag pushes (`vMAJOR.MINOR[.PATCH]`):**
  - Derives `versionName` and `versionCode = major * 10000 + minor * 100 + patch` (minor and patch below 100), passing `-PappVersionName` and `-PappVersionCode` to Gradle (plus `APP_VERSION_NAME` / `APP_VERSION_CODE` env vars).
  - Publishes the signed AAB (and optional APK / `mapping.txt`) to a GitHub Release without using workflow artifact storage.
  - Downloads the AAB from the GitHub Release, reads optional release notes from `<playstore_dir>/release-notes-<version>.txt`, extracts `.so` build-ID symbol files when present, authenticates via Workload Identity Federation, and uploads to Google Play.
  - Supports optional `play_changes_not_sent_for_review` (`false` by default) and automatically retries once with `changesNotSentForReview: true` (emitting a warning) if Google Play refuses automatic review submission (for example, after a policy rejection).

## Example Caller

```yaml
on:
  push:
    branches: [main]
    tags: ['v*']
  pull_request:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  ci:
    permissions:
      contents: write
      id-token: write
    uses: shizoe/kali-workflows/.github/workflows/android-play.yml@v1
    with:
      app_name: MyApp
      package_name: com.example.app
      wif_workload_identity_provider: ${{ vars.WIF_PROVIDER }}
      wif_service_account: ${{ vars.WIF_SERVICE_ACCOUNT }}
      play_track: ${{ vars.PLAY_TRACK || 'internal' }}
    secrets:
      KEYSTORE_BASE64: ${{ secrets.APP_KEYSTORE_BASE64 }}
      KEYSTORE_PASSWORD: ${{ secrets.APP_KEYSTORE_PASSWORD }}
      KEY_ALIAS: ${{ secrets.APP_KEY_ALIAS }}
      KEY_PASSWORD: ${{ secrets.APP_KEY_PASSWORD }}
```
