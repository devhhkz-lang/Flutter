#!/bin/sh
# Показываем только импорты HTTP, нарушающие границу слоя данных.
set -eu
bad=$(grep -rl 'package:http/' lib | grep -vE '(^lib/core/api/|_repository\.dart$)' || true)
if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
