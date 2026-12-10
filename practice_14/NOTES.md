# Practice 14

В версии `1.0.1+2` часть `1.0.1` показывает версию пользователю, а `2` — номер сборки для системы распространения. Номер сборки увеличивается при каждой новой загрузке релиза.

Параметры fromEnvironment задаются при сборке. Debug-настройка меняет адрес во время работы и сохраняет его в SharedPreferences. Release использует только адрес сборки, чтобы пользователи не могли случайно переключить сервер.

## Проверка локального релиза Users 1.0.1+2

Production-хост — jsonplaceholder.typicode.com. В архиве releases/1.0.1+2/ лежат arm64 APK, символы данной сборки, AAB и отчёты apksigner и aapt. Архив исключён из Git.

| Артефакт | Размер в байтах |
|---|---:|
| Release APK arm64 | 17896997 |
| Debug APK (универсальный) | 162875833 |
| Release AAB | 52357734 |

Debug APK содержит несколько ABI, поэтому разница размеров включает и архитектуры, и режим сборки.
SHA-256 APK: `b95e265e25515f3bb4734b022a16852047ca2f300082db29bdd7f9c12b4d5511`.

Подпись проверена apksigner. Отпечаток сертификата внутри APK совпал с сертификатом ключа загрузки (CN=Dulat, O=Users Practice, C=KZ). Вывод keytool -printcert:

```text
Owner: CN=Dulat, O=Users Practice, C=KZ
Issuer: CN=Dulat, O=Users Practice, C=KZ
Serial number: 73f49eb829c69ce1
Valid from: Thu Dec 03 15:56:35 ALMT 2026 until: Mon Apr 20 15:56:35 ALMT 2054
Certificate fingerprints:
	 SHA1: 90:0B:F6:D9:85:A8:8C:96:CA:AD:4E:15:93:6D:9C:D2:4F:8C:9A:8C
	 SHA256: EC:83:3B:60:44:D1:09:D0:D8:3F:99:54:C4:6C:26:87:CC:AB:F9:F3:D8:54:FC:98:1D:F8:A8:98:4E:99:B6:C8
Signature algorithm name: SHA256withRSA
Subject Public Key Algorithm: 2048-bit RSA key
Version: 3

Extensions: 

#1: ObjectId: 2.5.29.14 Criticality=false
SubjectKeyIdentifier [
KeyIdentifier [
0000: 92 9E 0A 81 64 D3 C6 45   EC 84 1C C5 32 B9 BD B9  ....d..E....2...
0010: 25 A6 86 76                                        %..v
]
]
```

## Диагностика

Обфускация меняет имена в стеках ошибок. Для расшифровки сохранённого стека arm64 нужна таблица символов именно этой версии и сборки:

```sh
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

## Защита ключа

Ключ находится вне проекта. Место независимой резервной копии указывает владелец после её создания. Пароль в заметках не хранится.
Имея ключ подписи и его пароль, другой человек может подписать поддельное обновление с тем же applicationId. При Play App Signing ключ загрузки и ключ подписи распространяемых APK различаются. Утечка ключа загрузки требует обращения за его заменой. Для отправки сборки в Play также нужен доступ к аккаунту.

При утечке сначала отзывают или меняют скомпрометированный секрет. Пример очистки в изолированной копии репозитория (команды не выполнялись):

```sh
git filter-repo --invert-paths --path-glob '*.jks' --path-glob '*.keystore' --path-glob '*key.properties'
git push --force --mirror origin
```

Перед переписыванием истории согласуют замену всех ссылок с командой и восстановление её рабочих копий.
