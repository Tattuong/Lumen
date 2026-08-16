import '../../models/note.dart';
import 'lumen_note.dart';

class DemoSeed {
  DemoSeed._();

  static const flagKey = 'lmn_demo_seed';

  static List<Note> notes([DateTime? now]) {
    final t = now ?? DateTime.now();
    Note n({
      required String id,
      required String title,
      required String body,
      required int color,
      required String spaceId,
      NoteKind kind = NoteKind.note,
      String mood = 'none',
      bool pinned = false,
      bool flagged = false,
      DateTime? remindAt,
      required int hoursAgo,
      int daysAgo = 0,
    }) {
      final at = t.subtract(Duration(days: daysAgo, hours: hoursAgo));
      return Note(
        id: id,
        title: title,
        body: body,
        color: color,
        pinned: pinned,
        spaceId: spaceId,
        kind: kind,
        mood: mood,
        flagged: flagged,
        remindAt: remindAt,
        createdAt: at,
        updatedAt: at,
      );
    }

    final pages = <Note>[];
    for (var i = 0; i <= 5; i++) {
      final day = t.subtract(Duration(days: i));
      final key = LumenNote.dayKey(day);
      pages.add(Note(
        id: 'today_$key',
        title: LumenNote.todayTitle(day),
        body: i == 0
            ? 'Morning light.\nCall the studio at 9.\nKeep the desk clear after lunch.'
            : 'A quiet day. One line was enough.',
        color: 0,
        pinned: false,
        spaceId: 'home',
        kind: NoteKind.today,
        mood: 'clear',
        dayKey: key,
        createdAt: day,
        updatedAt: day,
      ));
    }

    return [
      ...pages,
      n(id: 'seed_pin', title: 'Keep this warm', body: 'The line I do not want to cool.', color: 0, spaceId: 'home', pinned: true, mood: 'calm', hoursAgo: 1),
      n(id: 'seed_catch', title: '', body: 'A lighter place to think.', color: 2, spaceId: 'ideas', mood: 'dusk', hoursAgo: 2),
      n(id: 'seed_list', title: 'Desk list', body: '- [x] Paper\n- [ ] Ink\n- [ ] Quiet hour', color: 1, spaceId: 'home', kind: NoteKind.list, mood: 'clear', hoursAgo: 3),
      n(id: 'seed_flag', title: 'Ask Maya', body: 'The folio proof. Friday.', color: 3, spaceId: 'work', flagged: true, mood: 'fire', hoursAgo: 5, remindAt: t.add(const Duration(hours: 3))),
      n(id: 'seed_trip', title: 'Lisbon light', body: 'Yellow trams. Late coffee. One notebook.', color: 5, spaceId: 'travel', mood: 'clear', hoursAgo: 8),
      n(id: 'seed_bags', title: 'Pack', body: '- [ ] Passport\n- [ ] Charger\n- [ ] Soft shoes', color: 5, spaceId: 'travel', kind: NoteKind.list, hoursAgo: 10),
      n(id: 'seed_idea', title: 'Stacked paper', body: 'Spaces as a desk of sheets. People come back for Tomorrow.', color: 0, spaceId: 'ideas', mood: 'dusk', hoursAgo: 14),
      n(id: 'seed_meet', title: 'Studio notes', body: 'With: Ana\n- [x] Proofs\n- [ ] Next folio', color: 3, spaceId: 'work', kind: NoteKind.list, mood: 'clear', hoursAgo: 18),
      n(id: 'seed_home', title: 'Sunday table', body: 'Bread. Open window. No phone until noon.', color: 1, spaceId: 'home', mood: 'calm', hoursAgo: 20),
      n(id: 'seed_later', title: 'Read later', body: 'The essay on quiet rooms.', color: 4, spaceId: 'later', daysAgo: 2, hoursAgo: 4),
      n(id: 'seed_cool', title: 'Old spark', body: 'It can rest now.', color: 4, spaceId: 'later', mood: 'dusk', daysAgo: 4, hoursAgo: 2),
      n(id: 'seed_kyoto', title: 'Kyoto walk', body: 'Rain on stone. One red gate.', color: 5, spaceId: 'travel', mood: 'calm', daysAgo: 3, hoursAgo: 6),
      n(id: 'seed_work2', title: 'Invoice', body: 'Send the quiet-desk pack.', color: 3, spaceId: 'work', daysAgo: 1, hoursAgo: 7),
      n(id: 'seed_idea2', title: 'Gold hairline', body: 'Not candy. A thin foil edge.', color: 0, spaceId: 'ideas', daysAgo: 2, hoursAgo: 9),
    ];
  }

  static const tomorrowLine = 'Call the studio at 9.';
}
