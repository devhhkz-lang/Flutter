# Practice 13 · Where Things Go

Приложение пользователей из практики 12. Общий API и хранилище находятся в lib/core, экраны и модели сгруппированы в lib/features. Фильтр города доступен в настройках.

После клонирования перейдите в practice_13 и выполните flutter pub get. Обычный запуск — flutter run. Для показа без сети используйте flutter run --dart-define=DEMO=true. После демонстрационного входа появятся Alice и Dana.

Тесты используют FakeUserRepository, MockClient и виртуальное время Flutter. Разбор стека и контрольных поломок приведён в NOTES.md.

## Результаты проверки

Полный запуск тестов с установленными зависимостями занял 3.1 с. Последняя команда завершилась с кодом 0 и пустым выводом.

```text
$ flutter analyze --no-pub
Analyzing practice_13...                                        
No issues found! (ran in 1.3s)

$ dart format .
Formatted 39 files (0 changed) in 0.04 seconds.

$ flutter test --no-pub --reporter expanded
00:00 +0: loading /Users/admin/Projects/practice_13/test/features/users/user_test.dart
00:00 +0: /Users/admin/Projects/practice_13/test/features/users/user_test.dart: parses user 1, city and latitude
00:00 +1: /Users/admin/Projects/practice_13/test/features/users/user_test.dart: parses user 1, city and latitude
00:00 +2: /Users/admin/Projects/practice_13/test/features/users/users_model_test.dart: NoConnection sets error and clears loading
00:00 +3: /Users/admin/Projects/practice_13/test/features/users/users_model_test.dart: NoConnection sets error and clears loading
00:00 +4: /Users/admin/Projects/practice_13/test/features/users/user_test.dart: Geo rejects numeric latitude in the wire format
00:00 +5: /Users/admin/Projects/practice_13/test/features/users/user_repository_test.dart: getById maps HTTP 404
00:00 +6: /Users/admin/Projects/practice_13/test/features/users/users_screen_test.dart: shows the offline view and Retry
00:00 +7: /Users/admin/Projects/practice_13/test/features/users/users_screen_test.dart: shows the offline view and Retry
00:00 +8: /Users/admin/Projects/practice_13/test/features/users/users_screen_test.dart: shows the offline view and Retry
00:00 +9: /Users/admin/Projects/practice_13/test/features/users/users_screen_test.dart: shows the offline view and Retry
00:00 +10: All tests passed!

$ tool/check_layers.sh
```
