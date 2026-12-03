import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:practice_14/features/settings/settings_model.dart';
import 'package:practice_14/features/users/users_model.dart';
import 'package:practice_14/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

class _UnusedPreferences extends Fake implements SharedPreferencesAsync {}

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    const delay = Duration(milliseconds: 100);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));
    final first = model.load();
    await tester.pump(delay);
    await first;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              _UnusedPreferences(),
              dark: false,
              city: null,
              avatarPath: null,
            ),
          ),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay);
    await tester.pump();
    expect(find.text('No connection'), findsOneWidget);
  });
}
