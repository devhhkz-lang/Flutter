part of 'login_screen.dart';

class _Login extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<ProfileState>().login(email.text.trim(), password.text);
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } on PlatformException catch (e) {
      if (mounted) setState(() => error = 'Не удалось сохранить вход в связке ключей (${e.code}).');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Что готовим?')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Учебный вход: demo@lab.test / mealplan'),
          TextFormField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Почта'),
            validator: (v) => v != null && v.contains('@') ? null : 'Введите почту',
          ),
          TextFormField(
            controller: password,
            decoration: const InputDecoration(labelText: 'Пароль'),
            obscureText: true,
            validator: (v) => v == null || v.isEmpty ? 'Введите пароль' : null,
          ),
          if (error != null) Text(error!),
          FilledButton(
            onPressed: busy ? null : submit,
            child: busy ? const CircularProgressIndicator() : const Text('Войти'),
          ),
        ],
      ),
    ),
  );
}
