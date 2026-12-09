import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'profile_state.dart';

part 'login_screen_login.dart';

/// Демонстрационные реквизиты позволяют повторить вход без сервера авторизации.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _Login();
}
