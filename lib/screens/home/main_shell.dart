import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/services/sound_service.dart';
import '../../models/app_theme_preset.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../notes/light_screen.dart';
import '../notes/notes_home_screen.dart';
import '../notes/spaces_screen.dart';
import '../shop/shop_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    AppTabs.index.addListener(_onTab);
  }

  void _onTab() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppTabs.index.removeListener(_onTab);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = AppTabs.index.value;
    context.watch<ShopProvider>();
    final look = context.ftrTheme;
    final pages = const [
      NotesHomeScreen(),
      LightScreen(),
      SpacesScreen(),
      ShopScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FtrBackground(child: pages[index]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: look.navBar,
          border: Border(top: BorderSide(color: look.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.sticky_note_2_outlined, label: AppStrings.t(context, 'navNotes'), selected: index == 0, onTap: () { SoundService.instance.tap(); AppTabs.goNotes(); }),
                _NavItem(icon: Icons.wb_sunny_outlined, label: AppStrings.t(context, 'navLight'), selected: index == 1, onTap: () { SoundService.instance.tap(); AppTabs.goLight(); }),
                _NavItem(icon: Icons.layers_outlined, label: AppStrings.t(context, 'navSpaces'), selected: index == 2, onTap: () { SoundService.instance.tap(); AppTabs.goSpaces(); }),
                _NavItem(icon: Icons.storefront_outlined, label: AppStrings.t(context, 'navShop'), selected: index == 3, onTap: () { SoundService.instance.tap(); AppTabs.goShop(); }),
                _NavItem(icon: Icons.person_outline_rounded, label: AppStrings.t(context, 'navYou'), selected: index == 4, onTap: () { SoundService.instance.tap(); AppTabs.goYou(); }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.lumenAccent : AppColors.navInactive;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
