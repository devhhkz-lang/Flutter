# Разбор стека

Воспроизведение: `dart tool/reproduce_trace.dart`.

```text
Unhandled exception:
type 'String' is not a subtype of type 'num' in type cast
#0      new Plan.fromJson (package:lab2/features/plans/plan.dart:23:20)
#1      main (file:///Users/admin/Projects/lab2/tool/reproduce_trace.dart:5:8)
#2      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
#3      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
```

Первый собственный кадр: Plan.fromJson, lib/features/plans/plan.dart, строка 23, столбец 20. Сервер прислал строку вместо числа порций. Ошибку фиксирует тест «Строка вместо порций».
