import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/notes/lumen_note.dart';
import '../../core/notes/note_templates.dart';
import '../../models/note.dart';
import '../../providers/notes_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import 'note_editor_screen.dart';
import 'note_tray_screen.dart';

enum _DeskFilter { all, warm, lists, flagged, due }

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  final _catch = TextEditingController();
  var _openFab = false;
  var _filter = _DeskFilter.all;

  @override
  void dispose() {
    _catch.dispose();
    super.dispose();
  }

  String _hello(BuildContext context) {
    final h = DateTime.now().hour;
    if (h < 12) return AppStrings.t(context, 'goodMorning');
    if (h < 18) return AppStrings.t(context, 'goodAfternoon');
    return AppStrings.t(context, 'goodEvening');
  }

  Future<void> _open(Note note) async {
    if (note.locked && !await _unlock(context, note)) return;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NoteEditorScreen(note: note)));
  }

  Future<bool> _unlock(BuildContext context, Note note) async {
    final store = context.read<NotesProvider>();
    if (!note.locked || !store.hasLockPin) return true;
    final pin = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(ctx, 'lockedNote')),
        content: TextField(controller: pin, obscureText: true, keyboardType: TextInputType.number, maxLength: 4, decoration: InputDecoration(hintText: AppStrings.t(ctx, 'enterPin'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(ctx, 'skipOnboard'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, store.unlockWith(pin.text)), child: Text(AppStrings.t(ctx, 'unlockNote'))),
        ],
      ),
    );
    if (ok != true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.t(context, 'pinWrong'))));
    }
    return ok == true;
  }

  Future<void> _templates() async {
    setState(() => _openFab = false);
    final tpl = await showModalBottomSheet<NoteTemplate>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(AppStrings.t(ctx, 'templates'), textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            for (final t in NoteTemplate.all)
              ListTile(
                title: Text(AppStrings.t(ctx, t.titleKey), style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (tpl == null || !mounted) return;
    final notes = context.read<NotesProvider>();
    final draft = notes.createFromTemplate(tpl);
    await notes.upsert(draft.copyWith(title: AppStrings.t(context, tpl.titleKey)));
    if (!mounted) return;
    await _open(draft.copyWith(title: AppStrings.t(context, tpl.titleKey)));
  }

  Future<void> _actions(Note note) async {
    final store = context.read<NotesProvider>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            ListTile(leading: const Icon(Icons.push_pin_outlined), title: Text(AppStrings.t(ctx, note.pinned ? 'unpinNote' : 'pinNote')), onTap: () { store.togglePin(note.id); Navigator.pop(ctx); }),
            ListTile(leading: const Icon(Icons.flag_outlined), title: Text(AppStrings.t(ctx, note.flagged ? 'unflag' : 'flag')), onTap: () { store.flag(note.id); Navigator.pop(ctx); }),
            ListTile(leading: const Icon(Icons.alarm_outlined), title: Text(AppStrings.t(ctx, 'remind')), onTap: () async {
              Navigator.pop(ctx);
              final now = DateTime.now();
              final date = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 365)), initialDate: now);
              if (date == null || !mounted) return;
              final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))));
              if (time == null || !mounted) return;
              await store.remind(note.id, DateTime(date.year, date.month, date.day, time.hour, time.minute));
            }),
            ListTile(leading: const Icon(Icons.copy_outlined), title: Text(AppStrings.t(ctx, 'duplicate')), onTap: () async { Navigator.pop(ctx); final copy = await store.duplicate(note.id); if (copy != null && mounted) _open(copy); }),
            ListTile(leading: const Icon(Icons.archive_outlined), title: Text(AppStrings.t(ctx, 'archive')), onTap: () { store.archive(note.id, value: true); Navigator.pop(ctx); }),
            ListTile(leading: const Icon(Icons.delete_outline), title: Text(AppStrings.t(ctx, 'deleteNote')), onTap: () { store.trash(note.id); Navigator.pop(ctx); }),
          ],
        ),
      ),
    );
  }

  Future<void> _create({NoteKind kind = NoteKind.note}) async {
    setState(() => _openFab = false);
    final note = context.read<NotesProvider>().createDraft(kind: kind);
    await _open(note);
  }

  Future<void> _submitCatch() async {
    final line = _catch.text.trim();
    if (line.isEmpty) return;
    _catch.clear();
    context.read<NotesProvider>().setQuery('');
    final note = await context.read<NotesProvider>().catchLine(line);
    if (!mounted) return;
    await _open(note);
  }

  List<Note> _applyFilter(List<Note> notes) {
    switch (_filter) {
      case _DeskFilter.all:
        return notes;
      case _DeskFilter.warm:
        return notes.where((n) => LumenNote.warmth(n) >= 0.7).toList();
      case _DeskFilter.lists:
        return notes.where((n) => n.kind == NoteKind.list || LumenNote.checks(n.body).isNotEmpty).toList();
      case _DeskFilter.flagged:
        return notes.where((n) => n.flagged).toList();
      case _DeskFilter.due:
        return notes.where((n) => n.isDue || n.remindAt != null).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>();
    final shop = context.watch<ShopProvider>();
    final today = notes.today;
    final pinned = _applyFilter(notes.pinned);
    final recent = _applyFilter(notes.recent);
    final searching = notes.query.isNotEmpty;
    final ink = AppColors.ink(context);

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.t(context, 'appName'),
                            style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ),
                        CoinBalanceChip(
                          onTap: shop.isBillingDisabled ? () => AppTabs.goShop() : () => CoinPurchaseSheet.show(context),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _CatchField(controller: _catch, onSubmit: _submitCatch, onSearch: notes.setQuery),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_hello(context), style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w800, color: ink, height: 1.1)),
                        if (notes.spaceFilter != null || notes.tagFilter != null) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (notes.spaceFilter != null)
                                InputChip(
                                  label: Text(notes.spaces.where((s) => s.id == notes.spaceFilter).firstOrNull?.name ?? AppStrings.t(context, 'spaces')),
                                  onDeleted: () => notes.setSpaceFilter(null),
                                  deleteIconColor: AppColors.primary,
                                  backgroundColor: AppColors.primarySoft,
                                  side: BorderSide.none,
                                ),
                              if (notes.tagFilter != null)
                                InputChip(
                                  label: Text('#${notes.tagFilter}'),
                                  onDeleted: () => notes.setTagFilter(null),
                                  deleteIconColor: AppColors.primary,
                                  backgroundColor: AppColors.primarySoft,
                                  side: BorderSide.none,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!searching && notes.due.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Material(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                        child: ListTile(
                          leading: const Icon(Icons.alarm_rounded, color: AppColors.primary),
                          title: Text(AppStrings.t(context, 'overdueBanner', {'n': '${notes.due.length}'}), style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NoteTrayScreen(tray: NoteTray.due))),
                        ),
                      ),
                    ),
                  ),
                if (!searching && today != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: _TodayHero(note: today, extras: shop.hasPaperPack, onTap: () => _open(today)),
                    ),
                  ),
                if (!searching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(label: AppStrings.t(context, 'filterAll'), selected: _filter == _DeskFilter.all, onTap: () => setState(() => _filter = _DeskFilter.all)),
                            const SizedBox(width: 8),
                            _FilterChip(label: AppStrings.t(context, 'filterWarm'), selected: _filter == _DeskFilter.warm, onTap: () => setState(() => _filter = _DeskFilter.warm)),
                            const SizedBox(width: 8),
                            _FilterChip(label: AppStrings.t(context, 'filterLists'), selected: _filter == _DeskFilter.lists, onTap: () => setState(() => _filter = _DeskFilter.lists)),
                            const SizedBox(width: 8),
                            _FilterChip(label: AppStrings.t(context, 'filterFlagged'), selected: _filter == _DeskFilter.flagged, onTap: () => setState(() => _filter = _DeskFilter.flagged)),
                            const SizedBox(width: 8),
                            _FilterChip(label: AppStrings.t(context, 'filterDue'), selected: _filter == _DeskFilter.due, onTap: () => setState(() => _filter = _DeskFilter.due)),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!searching && notes.allTags.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final tag in notes.allTags.take(8))
                            ActionChip(
                              label: Text('#$tag'),
                              onPressed: () => notes.setTagFilter(tag),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: AppColors.border),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (pinned.isNotEmpty && !searching) ...[
                  SliverToBoxAdapter(child: _SectionLabel(AppStrings.t(context, 'pinned'))),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    sliver: SliverToBoxAdapter(child: _Masonry(notes: pinned, extras: shop.hasPaperPack, onOpen: _open, onHold: _actions)),
                  ),
                ],
                if (recent.isNotEmpty) ...[
                  if (!searching) SliverToBoxAdapter(child: _SectionLabel(AppStrings.t(context, 'recent'))),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    sliver: SliverToBoxAdapter(child: _Masonry(notes: recent, extras: shop.hasPaperPack, onOpen: _open, onHold: _actions)),
                  ),
                ] else if (searching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(AppStrings.t(context, 'noMatches'), textAlign: TextAlign.center, style: GoogleFonts.nunito(color: AppColors.muted(context))),
                    ),
                  ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 16,
              child: _FabMenu(
                open: _openFab,
                onToggle: () => setState(() => _openFab = !_openFab),
                onToday: () => _create(kind: NoteKind.today),
                onList: () => _create(kind: NoteKind.list),
                onNote: () => _create(),
                onTemplate: _templates,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final ValueChanged<String> onSearch;

  const _CatchField({required this.controller, required this.onSubmit, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: TextField(
        controller: controller,
        onChanged: onSearch,
        onSubmitted: (_) => onSubmit(),
        textInputAction: TextInputAction.done,
        style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink(context)),
        decoration: InputDecoration(
          hintText: AppStrings.t(context, 'catchHint'),
          hintStyle: GoogleFonts.nunito(color: AppColors.textMuted, fontWeight: FontWeight.w600),
          prefixIcon: const Icon(Icons.wb_sunny_outlined, color: AppColors.primary),
          suffixIcon: IconButton(onPressed: onSubmit, icon: const Icon(Icons.arrow_upward_rounded, color: AppColors.primary)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)),
        ),
      ),
    );
  }
}

class _TodayHero extends StatelessWidget {
  final Note note;
  final bool extras;
  final VoidCallback onTap;

  const _TodayHero({required this.note, required this.extras, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mood = NoteMood.of(note.mood);
    final paper = mood.paper(AppColors.paperAt(note.color, extras: extras));
    final prompt = LumenNote.promptForHour(DateTime.now().hour);
    final progress = LumenNote.progress(note.body);
    return Material(
      color: paper,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.t(context, 'todayPage').toUpperCase(), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: AppColors.primary)),
              const SizedBox(height: 6),
              Text(note.title, style: GoogleFonts.nunito(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(note.body.trim().isEmpty ? prompt : note.snippet, maxLines: 3, overflow: TextOverflow.ellipsis, style: GoogleFonts.nunito(fontSize: 16, height: 1.35, color: AppColors.textPrimary.withValues(alpha: 0.72))),
              if (progress.total > 0) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.done / progress.total,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(AppStrings.t(context, 'checksLeft', {'done': '${progress.done}', 'total': '${progress.total}'}), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.textPrimary)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
      child: Text(text.toUpperCase(), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.muted(context))),
    );
  }
}

class _FabMenu extends StatelessWidget {
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onToday;
  final VoidCallback onList;
  final VoidCallback onNote;
  final VoidCallback onTemplate;

  const _FabMenu({required this.open, required this.onToggle, required this.onToday, required this.onList, required this.onNote, required this.onTemplate});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (open) ...[
          _MiniFab(label: AppStrings.t(context, 'todayPage'), icon: Icons.wb_sunny_outlined, onTap: onToday),
          const SizedBox(height: 8),
          _MiniFab(label: AppStrings.t(context, 'templates'), icon: Icons.auto_awesome_outlined, onTap: onTemplate),
          const SizedBox(height: 8),
          _MiniFab(label: AppStrings.t(context, 'newList'), icon: Icons.checklist_rounded, onTap: onList),
          const SizedBox(height: 8),
          _MiniFab(label: AppStrings.t(context, 'newNote'), icon: Icons.edit_outlined, onTap: onNote),
          const SizedBox(height: 10),
        ],
        FloatingActionButton(
          onPressed: onToggle,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onGold,
          child: Icon(open ? Icons.close_rounded : Icons.add_rounded),
        ),
      ],
    );
  }
}

class _MiniFab extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MiniFab({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border), boxShadow: AppColors.softShadow(opacity: 0.06)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _Masonry extends StatelessWidget {
  final List<Note> notes;
  final bool extras;
  final ValueChanged<Note> onOpen;
  final ValueChanged<Note> onHold;

  const _Masonry({required this.notes, required this.extras, required this.onOpen, required this.onHold});

  @override
  Widget build(BuildContext context) {
    final left = <Note>[];
    final right = <Note>[];
    for (var i = 0; i < notes.length; i++) {
      (i.isEven ? left : right).add(notes[i]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: [for (final n in left) Padding(padding: const EdgeInsets.only(bottom: 12), child: _NoteCard(note: n, extras: extras, onTap: () => onOpen(n), onHold: () => onHold(n)))])),
        const SizedBox(width: 12),
        Expanded(child: Column(children: [for (final n in right) Padding(padding: const EdgeInsets.only(bottom: 12), child: _NoteCard(note: n, extras: extras, onTap: () => onOpen(n), onHold: () => onHold(n)))])),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final bool extras;
  final VoidCallback onTap;
  final VoidCallback onHold;

  const _NoteCard({required this.note, required this.extras, required this.onTap, required this.onHold});

  @override
  Widget build(BuildContext context) {
    final warmth = LumenNote.warmth(note);
    final mood = NoteMood.of(note.mood);
    final paper = LumenNote.wash(mood.paper(AppColors.paperAt(note.color, extras: extras)), warmth);
    final checks = LumenNote.checks(note.body);
    final progress = LumenNote.progress(note.body);
    final ink = AppColors.textPrimary.withValues(alpha: 0.55 + warmth * 0.45);

    return Opacity(
      opacity: 0.72 + warmth * 0.28,
      child: Material(
        color: paper,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          onLongPress: onHold,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (note.pinned) ...[
                      const Icon(Icons.push_pin_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                    ],
                    if (note.flagged) ...[
                      const Icon(Icons.flag_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                    ],
                    if (note.locked) ...[
                      const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                    ],
                    if (note.remindAt != null) ...[
                      Icon(Icons.alarm_rounded, size: 14, color: note.isDue ? AppColors.error : AppColors.textSecondary),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(note.preview, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: ink, height: 1.2)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(LumenNote.warmthLabel(warmth), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary.withValues(alpha: 0.85))),
                if (checks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final line in checks.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(line.checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              line.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                decoration: line.checked ? TextDecoration.lineThrough : null,
                                color: ink.withValues(alpha: line.checked ? 0.45 : 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (progress.total > 3)
                    Text(AppStrings.t(context, 'checksLeft', {'done': '${progress.done}', 'total': '${progress.total}'}), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
                ] else if (note.snippet.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(note.snippet, maxLines: 4, overflow: TextOverflow.ellipsis, style: GoogleFonts.nunito(fontSize: 14, height: 1.35, color: ink.withValues(alpha: 0.7), fontWeight: FontWeight.w500)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
