import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/notes/lumen_note.dart';
import '../../models/app_theme_preset.dart';
import '../../models/note.dart';
import '../../providers/notes_provider.dart';
import '../../providers/shop_provider.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note note;

  const NoteEditorScreen({super.key, required this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late int _color;
  late bool _pinned;
  late String _spaceId;
  late NoteKind _kind;
  late String _mood;
  late bool _flagged;
  late bool _locked;
  DateTime? _remindAt;
  var _dirty = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note.title);
    _body = TextEditingController(text: widget.note.body);
    _color = widget.note.color;
    _pinned = widget.note.pinned;
    _spaceId = widget.note.spaceId;
    _kind = widget.note.kind;
    _mood = widget.note.mood;
    _flagged = widget.note.flagged;
    _locked = widget.note.locked;
    _remindAt = widget.note.remindAt;
    _title.addListener(_mark);
    _body.addListener(_mark);
  }

  void _mark() {
    _dirty = true;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  int get _paperCount {
    final extras = context.read<ShopProvider>().hasPaperPack;
    return extras ? AppColors.papers.length + AppColors.extraPapers.length : AppColors.papers.length;
  }

  Future<void> _persist() async {
    final next = widget.note.copyWith(
      title: _title.text,
      body: _body.text,
      color: _color,
      pinned: _pinned,
      spaceId: _spaceId,
      kind: _kind,
      mood: _mood,
      flagged: _flagged,
      locked: _locked,
      remindAt: _remindAt,
      clearRemind: _remindAt == null,
      updatedAt: DateTime.now(),
    );
    await context.read<NotesProvider>().upsert(next);
    if (_dirty && !next.isEmpty && mounted) {
      await context.read<ShopProvider>().rewardForNoteSave();
    }
    _dirty = false;
  }

  Future<void> _leave() async {
    await _persist();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final extras = context.watch<ShopProvider>().hasPaperPack;
    final paper = NoteMood.of(_mood).paper(AppColors.paperAt(_color, extras: extras));
    final spaces = context.watch<NotesProvider>().spaces;
    final ink = AppColors.textPrimary;
    final checks = LumenNote.checks(_body.text);
    final isToday = _kind == NoteKind.today;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: paper,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _leave,
                        icon: Icon(Icons.arrow_back_rounded, color: ink),
                      ),
                      const Spacer(),
                      _Squircle(
                        icon: _flagged ? Icons.flag_rounded : Icons.flag_outlined,
                        onTap: () => setState(() {
                          _flagged = !_flagged;
                          _dirty = true;
                        }),
                      ),
                      _Squircle(
                        icon: _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        onTap: () => setState(() {
                          _pinned = !_pinned;
                          _dirty = true;
                        }),
                      ),
                      _Squircle(
                        icon: _locked ? Icons.lock_rounded : Icons.lock_open_rounded,
                        onTap: () => setState(() {
                          _locked = !_locked;
                          _dirty = true;
                        }),
                      ),
                      _Squircle(
                        icon: Icons.alarm_outlined,
                        onTap: () async {
                          final now = DateTime.now();
                          final date = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 365)), initialDate: _remindAt ?? now);
                          if (date == null || !mounted) return;
                          final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_remindAt ?? now.add(const Duration(hours: 1))));
                          if (time == null || !mounted) return;
                          setState(() {
                            _remindAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                            _dirty = true;
                          });
                        },
                      ),
                      _Squircle(
                        icon: Icons.ios_share_rounded,
                        onTap: () {
                          final text = [_title.text, _body.text].where((s) => s.trim().isNotEmpty).join('\n\n');
                          if (text.isEmpty) return;
                          Share.share(text);
                        },
                      ),
                      if (!isToday)
                        _Squircle(
                          icon: Icons.delete_outline_rounded,
                          onTap: () async {
                            await context.read<NotesProvider>().delete(widget.note.id);
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                    children: [
                      TextField(
                        controller: _title,
                        readOnly: isToday,
                        style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w800, color: ink, height: 1.2),
                        decoration: InputDecoration(
                          hintText: AppStrings.t(context, 'noteTitle'),
                          hintStyle: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w800, color: ink.withValues(alpha: 0.28)),
                          border: InputBorder.none,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      if (isToday)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(LumenNote.promptForHour(DateTime.now().hour), style: GoogleFonts.nunito(fontSize: 16, color: ink.withValues(alpha: 0.5))),
                        ),
                      if (checks.isNotEmpty) ...[
                        for (var i = 0; i < checks.length; i++)
                          InkWell(
                            onTap: () => setState(() {
                              _body.text = LumenNote.toggleLine(_body.text, i);
                              _dirty = true;
                            }),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Icon(checks[i].checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: context.lumenAccent),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      checks[i].text.isEmpty ? '…' : checks[i].text,
                                      style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        decoration: checks[i].checked ? TextDecoration.lineThrough : null,
                                        color: ink.withValues(alpha: checks[i].checked ? 0.4 : 0.88),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                      TextField(
                        controller: _body,
                        maxLines: null,
                        minLines: 8,
                        style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w500, color: ink.withValues(alpha: 0.88), height: 1.45),
                        decoration: InputDecoration(
                          hintText: AppStrings.t(context, 'noteBody'),
                          hintStyle: GoogleFonts.nunito(fontSize: 18, color: ink.withValues(alpha: 0.28)),
                          border: InputBorder.none,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(() {
                              _body.text = LumenNote.asList(_body.text);
                              _kind = NoteKind.list;
                              _dirty = true;
                            }),
                            icon: Icon(Icons.checklist_rounded, color: context.lumenAccent),
                            label: Text(AppStrings.t(context, 'makeList'), style: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: context.lumenAccent)),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() {
                              _body.text = LumenNote.addCheck(_body.text);
                              _kind = NoteKind.list;
                              _dirty = true;
                            }),
                            icon: Icon(Icons.add_box_outlined, color: context.lumenAccent),
                            label: Text(AppStrings.t(context, 'addCheck'), style: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: context.lumenAccent)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(AppStrings.t(context, 'mood').toUpperCase(), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: ink.withValues(alpha: 0.45))),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final mood in NoteMood.all)
                            ChoiceChip(
                              label: Text(mood.label),
                              selected: _mood == mood.id,
                              avatar: Icon(mood.icon, size: 16, color: ink),
                              selectedColor: mood.tint,
                              onSelected: (_) => setState(() {
                                _mood = mood.id;
                                _dirty = true;
                              }),
                              labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: ink),
                              side: BorderSide(color: _mood == mood.id ? context.lumenAccent : AppColors.border),
                              backgroundColor: Colors.white.withValues(alpha: 0.4),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (var i = 0; i < _paperCount; i++)
                            GestureDetector(
                              onTap: () => setState(() {
                                _color = i;
                                _dirty = true;
                              }),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.paperAt(i, extras: context.read<ShopProvider>().hasPaperPack),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _color == i ? context.lumenAccent : AppColors.textPrimary.withValues(alpha: 0.12),
                                    width: _color == i ? 2.5 : 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final space in spaces)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(space.name),
                                  selected: _spaceId == space.id,
                                  onSelected: (_) => setState(() {
                                    _spaceId = space.id;
                                    _dirty = true;
                                  }),
                                  selectedColor: context.lumenAccentSoft,
                                  labelStyle: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                  side: BorderSide(color: _spaceId == space.id ? context.lumenAccent : AppColors.border),
                                  backgroundColor: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(AppStrings.t(context, 'wordCount', {'n': '${'${_title.text} ${_body.text}'.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length}'}), style: GoogleFonts.nunito(color: ink.withValues(alpha: 0.45), fontSize: 13)),
                      Text(AppStrings.t(context, 'tagHint'), style: GoogleFonts.nunito(color: ink.withValues(alpha: 0.4), fontSize: 13)),
                      if (_remindAt != null)
                        Text('${AppStrings.t(context, 'remind')}  ${_remindAt!.month}/${_remindAt!.day} ${_remindAt!.hour.toString().padLeft(2, '0')}:${_remindAt!.minute.toString().padLeft(2, '0')}', style: GoogleFonts.nunito(color: context.lumenAccent, fontSize: 13, fontWeight: FontWeight.w700)),
                      Text(AppStrings.t(context, 'editedJustNow'), style: GoogleFonts.nunito(color: ink.withValues(alpha: 0.45), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Squircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _Squircle({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Material(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
