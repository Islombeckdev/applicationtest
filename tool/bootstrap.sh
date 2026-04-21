#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v flutter >/dev/null 2>&1; then
  echo "flutter topilmadi. Flutter SDK o‘rnating yoki PATH ga qo‘shing."
  exit 1
fi

flutter create --project-name kahoot_mvp --org com.example .
flutter pub get

echo "Keyingi qadamlar:"
echo "  dart pub global activate flutterfire_cli && flutterfire configure"
echo "  Firebase konsolida firestore.rules ni joylang"
echo "  flutter run"
