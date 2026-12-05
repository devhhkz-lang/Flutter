part of 'home.dart';

class _Home extends State<Home> {
  int tab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogueState>().load(context.read<ProfileState>().filter);
      context.read<PlanState>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    // select обновляет счётчик лишь при изменении количества записей.
    final count = context.select((PlanState s) => s.items.length);
    return Scaffold(
      appBar: AppBar(title: Text(['Что готовим?', 'План питания', 'Профиль'][tab])),
      body: [
        const CatalogueScreen(),
        PlansScreen(() => setState(() => tab = 0)),
        const SettingsScreen(),
      ][tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.menu_book), label: 'Рецепты'),
          NavigationDestination(
            icon: Badge(label: Text('$count'), child: const Icon(Icons.calendar_month)),
            label: 'Мой план',
          ),
          const NavigationDestination(icon: Icon(Icons.person), label: 'Профиль'),
        ],
      ),
    );
  }
}
