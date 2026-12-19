#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null || { echo 'Flutter stable is required' >&2; exit 1; }
cd "$(dirname "$0")/.."
flutter create --platforms=android --project-name lifelink_mobile .
