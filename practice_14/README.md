# Users · Practice 14

Flutter-клиент для просмотра пользователей с файловым кешем и офлайн-деморежимом.

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Android release

Create the local signing file at `android/key.properties` with
`storeFile`, `storePassword`, `keyAlias` and `keyPassword`.
Keep the keystore and its backup outside the repository.

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

The installable arm64 output is
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.
Archive that APK with `build/symbols` from the same build.

## Чек-лист релиза

Пункты составлены по методичке. Точный список из лекции нужно сверить со слайдами.

- [x] Идентификатор Android `kz.dulat.users` в Gradle.
- [x] Версия `1.0.1+2` в `pubspec.yaml`.
- [x] Файлы подписи исключены из Git через `.gitignore`.
- [ ] Свой ключ создан, сделана резервная копия и проверена подпись APK.
- [x] Параметры сборки в `env.dart`, конфигурации local и prod в `env/`.
- [ ] Деморежим и staging проверены на устройстве.
- [x] About и debug-настройка адреса API добавлены в Settings.
- [x] Имя Users и разрешение INTERNET заданы в основном манифесте.
- [x] Сгенерированы иконка, адаптивная иконка и заставка Android 12.
- [x] Собран arm64 APK с обфускацией, сохранены символы той же сборки — `releases/1.0.1+2/symbols/`.
- [x] Собран Android App Bundle — `releases/1.0.1+2/app-release.aab`.
- [ ] APK установлен из файла на телефон, проверены мобильная сеть, кеш, камера и поворот.
- [ ] Создан GitHub Release, приложен APK, добавлены два скриншота.
- [x] Анализ, форматирование, тесты и проверка слоёв прошли.
