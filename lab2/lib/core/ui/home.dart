import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/catalogue/catalogue_screen.dart';
import '../../features/catalogue/catalogue_state.dart';
import '../../features/plans/plan_state.dart';
import '../../features/plans/plans_screen.dart';
import '../../features/profile/profile_state.dart';
import '../../features/profile/settings_screen.dart';

part 'home_home.dart';

/// Первая загрузка происходит при входе, а не во время каждой перерисовки.
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}
