#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
bad_http=$(grep -rl 'package:http' lib/ | grep -Ev '^lib/core/api/|_repository\.dart$' || true)
bad_ui=$(grep -rl 'package:flutter/material' lib/ | grep -E '^lib/core/api/|_(model|repository)\.dart$' || true)
for violations in "$bad_http" "$bad_ui"; do
  if [ -n "$violations" ]; then printf '%s\n' "$violations"; fi
done
[ -z "$bad_http$bad_ui" ]
