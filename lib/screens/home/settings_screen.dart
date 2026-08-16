import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/notes/lumen_note.dart';
import '../../core/services/sound_service.dart';
import '../../models/app_theme_preset.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/note.dart';
import '../../providers/notes_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/app_ui.dart';
import '../notes/note_tray_screen.dart';
import '../privacy_policy_screen.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final sound = context.watch<SoundService>();
    final notes = context.watch<NotesProvider>();
    final ftr = context.ftrTheme;
    final warm = notes.desk.where((n) => n.kind != NoteKind.today && LumenNote.warmth(n) >= 0.7).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            AppStrings.t(context, 'you'),
            style: AppTypography.playfair(size: 30, color: context.lumenAccent),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.t(context, 'statsNotes', {'n': '${notes.notesThisWeek}'}), style: AppTypography.labelBold(size: 15, color: AppColors.ink(context))),
          const SizedBox(height: 4),
          Text(AppStrings.t(context, 'statsStreak', {'n': '${notes.todayStreak}'}), style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(AppStrings.t(context, 'statsWarm', {'n': '$warm'}), style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 18),
          _SettingsTile(
            icon: Icons.flag_outlined,
            title: AppStrings.t(context, 'flagged'),
            surfaceColor: ftr.surface,
            subtitle: '${notes.flagged.length}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.flagged))),
          ),
          _SettingsTile(
            icon: Icons.alarm_outlined,
            title: AppStrings.t(context, 'due'),
            surfaceColor: ftr.surface,
            subtitle: '${notes.due.length}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.due))),
          ),
          _SettingsTile(
            icon: Icons.archive_outlined,
            title: AppStrings.t(context, 'archived'),
            surfaceColor: ftr.surface,
            subtitle: '${notes.archived.length}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.archive))),
          ),
          _SettingsTile(
            icon: Icons.delete_outline,
            title: AppStrings.t(context, 'trash'),
            surfaceColor: ftr.surface,
            subtitle: '${notes.trashed.length}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.trash))),
          ),
          _SettingsTile(
            icon: Icons.history_rounded,
            title: AppStrings.t(context, 'pastDays'),
            surfaceColor: ftr.surface,
            subtitle: '${notes.pastDays.length}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.past))),
          ),
          _SettingsTile(
            icon: Icons.ios_share_rounded,
            title: AppStrings.t(context, 'exportNotes'),
            surfaceColor: ftr.surface,
            onTap: () => Share.share(notes.exportAll()),
          ),
          _SettingsTile(
            icon: Icons.lock_outline,
            title: AppStrings.t(context, 'lockPin'),
            surfaceColor: ftr.surface,
            subtitle: notes.hasLockPin ? '••••' : AppStrings.t(context, 'setPin'),
            onTap: () async {
              final pin = TextEditingController();
              final ok = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(AppStrings.t(ctx, 'setPin')),
                  content: TextField(controller: pin, keyboardType: TextInputType.number, maxLength: 4, obscureText: true),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(ctx, 'skipOnboard'))),
                    FilledButton(onPressed: () => Navigator.pop(ctx, pin.text), child: Text(AppStrings.t(ctx, 'apply'))),
                  ],
                ),
              );
              if (ok != null && ok.length >= 4) await notes.setLockPin(ok);
            },
          ),
          _SettingsTile(
            icon: Icons.volume_up_outlined,
            title: AppStrings.t(context, 'soundEffects'),
            surfaceColor: ftr.surface,
            trailing: Switch(
              value: sound.enabled,
              onChanged: sound.setEnabled,
              activeColor: ftr.primaryLight,
            ),
          ),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: AppStrings.t(context, 'darkMode'),
            surfaceColor: ftr.surface,
            trailing: Switch(
              value: theme.isDarkMode,
              onChanged: (_) => theme.toggleTheme(),
              activeColor: ftr.primaryLight,
            ),
          ),
          _SettingsTile(
            icon: Icons.restart_alt_rounded,
            title: AppStrings.t(context, 'resetDefault'),
            surfaceColor: ftr.surface,
            subtitle: AppStrings.t(context, 'resetDefaultDesc'),
            onTap: () async {
              await context.read<ShopProvider>().resetLookToDefault();
              if (context.mounted) AppToast.show(context, title: AppStrings.t(context, 'applied'));
            },
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: AppStrings.t(context, 'privacyPolicy'),
            surfaceColor: ftr.surface,
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen())),
          ),
          _SettingsTile(
            icon: Icons.info_outline,
            title: AppStrings.t(context, 'about'),
            surfaceColor: ftr.surface,
            subtitle: AppStrings.t(context, 'version', {'v': '1.0.1'}),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? surfaceColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.surfaceColor,
  });

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LumenPaper(
        fill: surfaceColor ?? ftr.surface,
        fallbackRadius: 16,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: ListTile(
          leading: Icon(icon, color: ftr.isPremium ? ftr.glowColor : ftr.primary),
          title: Text(title, style: AppTypography.labelBold(size: 15, color: AppColors.textPrimary)),
          subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)) : null,
          trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted) : null),
        ),
      ),
    );
  }
}
