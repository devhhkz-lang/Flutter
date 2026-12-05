part of 'plan_editor.dart';

class _Editor extends State<PlanEditor> {
  final form = GlobalKey<FormState>();
  late Plan draft = widget.initial;
  bool dirty = false, busy = false;
  void change(Plan p) => setState(() {
    draft = p;
    dirty = true;
  });
  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final saved = await context.read<PlanState>().save(draft);
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> leave() async {
    if (busy) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти без сохранения?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Остаться')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Выйти')),
        ],
      ),
    );
    if (yes == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty && !busy,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) leave();
    },
    child: Scaffold(
      appBar: AppBar(title: Text(draft.title)),
      body: Form(
        key: form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PlanFields(draft, change),
            FilledButton(
              onPressed: busy ? null : save,
              child: busy ? const CircularProgressIndicator() : const Text('Сохранить'),
            ),
          ],
        ),
      ),
    ),
  );
}
