# Заметки к Practice 13

## Зависимости и виджеты

Если модель сама создаёт HTTP-репозиторий, уже на этапе arrange нельзя передать ей источник с заранее заданной ошибкой. Конструктор UsersModel принимает интерфейс, поэтому тест управляет ответом через FakeUserRepository.

У StatelessWidget есть свой элемент в дереве и область перестроения. Его видно по имени в DevTools.
Виджет с const-конструктором можно переиспользовать и отдельно проверить через pumpWidget.

## Разбор ошибки широты

В ответе на GET /users у пользователя № 1 (Leanne Graham) заменили строку "-37.3159" числом -37.3159 в address.geo.lat. Ответ передан через MockClient в настоящий парсер. Для записи исходного стека временно пропустили TypeError через обработчик репозитория.

```text
Shell: type 'double' is not a subtype of type 'String' in type cast
Shell: #0      new Geo.fromJson (package:practice_13/features/users/geo.dart:5:35)
Shell: #1      new Address.fromJson (package:practice_13/features/users/address.dart:17:14)
Shell: #2      new User.fromJson (package:practice_13/features/users/user.dart:43:24)
Shell: #3      HttpUserRepository._parse (package:practice_13/features/users/http_user_repository.dart:58:19)
Shell: #4      HttpUserRepository._fetch (package:practice_13/features/users/http_user_repository.dart:41:9)
Shell: <asynchronous suspension>
Shell: #5      HttpUserRepository.getAll (package:practice_13/features/users/http_user_repository.dart:20:21)
Shell: <asynchronous suspension>
Shell: #6      UsersModel.load (package:practice_13/features/users/users_model.dart:23:22)
Shell: <asynchronous suspension>
Shell: #7      main.<anonymous closure> (file:///Users/admin/Projects/practice_13/test/features/users/user_repository_test.dart:53:11)
Shell: <asynchronous suspension>
Shell: #8      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:15)
Shell: <asynchronous suspension>
Shell: #9      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
Shell: <asynchronous suspension>
Shell: #10     Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
Shell: <asynchronous suspension>
Shell: 
Shell:
```

Сообщение объясняет несовпадение типов double и String. В кадре #0 Geo.fromJson указаны файл, строка и столбец приведения типа. Дальше идут Address.fromJson, User.fromJson и разбор ответа в HttpUserRepository. Метка <asynchronous suspension> указывает переход через await на пути до UsersModel.load.

В #0 проверяется контракт формата координат, а репозиторий знает источник данных и преобразует ошибку ответа в BadResponseException('users: lat is not a String'). Модель снимает флаг загрузки и передаёт ошибку экрану.

## Контрольные поломки

При пустом обработчике ошибки сети тест модели получил null. После замены Retry на Try again widget-тест нашёл ноль кнопок Retry. При добавлении HTTP-импорта в users_screen.dart скрипт слоёв вывел путь этого экрана. После каждого эксперимента исходный код восстановлен.
