import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amina/features/navigation/fictive_demo_screen.dart';
import 'package:amina/features/navigation/d2_guest_entry.dart';

class FakeDemoStore implements DemoStore {
  String? raw;
  bool fail = false;
  int writes = 0;
  @override
  String? read() => raw;
  @override
  void write(String? value) {
    if (fail) throw StateError('storage unavailable');
    raw = value;
    writes++;
  }
}
Future<void> openDemo(WidgetTester tester, FakeDemoStore store) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(MaterialApp(home: FictiveDemoScreen(store: store)));
  await tester.pumpAndSettle();
}
Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('fixed labels and strict schema', () {
    expect(DemoState.decode(null).current, isNull);
    expect(DemoState.decode(const DemoState().choose('Bienvenue').encode()).current, 'Bienvenue');
    expect(() => const DemoState().choose('not allowed'), throwsFormatException);
    expect(() => DemoState.decode('{"version":1,"current":"inconnu","previous":null}'), throwsFormatException);
    expect(() => DemoState.decode('{"version":1,"current":null,"previous":null,"extra":1}'), throwsFormatException);
    expect(() => DemoState.decode(List.filled(257, 'x').join()), throwsFormatException);
  });

  testWidgets('create, edit, reopen, delete, reopen, restore, reset', (tester) async {
    final store = FakeDemoStore();
    await openDemo(tester, store);
    await tap(tester, 'qa-demo-Bienvenue');
    expect(DemoState.decode(store.raw).current, 'Bienvenue');
    await tap(tester, 'qa-demo-Decouverte');
    await openDemo(tester, store);
    expect(DemoState.decode(store.raw).current, 'Decouverte');
    expect(tester.widget<Text>(find.byKey(const Key('qa-demo-current'))).data, 'Decouverte');
    await tap(tester, 'qa-demo-delete');
    expect(DemoState.decode(store.raw).current, isNull);
    await openDemo(tester, store);
    await tap(tester, 'qa-demo-restore');
    expect(DemoState.decode(store.raw).current, 'Decouverte');
    await tap(tester, 'qa-demo-reset');
    expect(store.raw, isNull);
  });

  testWidgets('malformed record remains untouched and buttons disabled', (tester) async {
    final store = FakeDemoStore()..raw = 'invalid';
    await openDemo(tester, store);
    expect(find.byKey(const Key('qa-demo-error')), findsOneWidget);
    expect(tester.widget<OutlinedButton>(find.byKey(const Key('qa-demo-Bienvenue'))).onPressed, isNull);
    expect(store.raw, 'invalid');
    expect(store.writes, 0);
  });

  testWidgets('write failure is not success', (tester) async {
    final store = FakeDemoStore()..fail = true;
    await openDemo(tester, store);
    await tap(tester, 'qa-demo-Bienvenue');
    expect(find.byKey(const Key('qa-demo-error')), findsOneWidget);
    expect(store.raw, isNull);
    expect(tester.widget<OutlinedButton>(find.byKey(const Key('qa-demo-Bienvenue'))).onPressed, isNull);
  });

  testWidgets('standard guest unchanged, optional demo only when injected', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: D2GuestEntry()));
    expect(find.byKey(const Key('qa-demo-open')), findsNothing);
    await tester.pumpWidget(MaterialApp(home: D2GuestEntry(
      demoAction: const Text('Demo marker', key: Key('qa-demo-open')),
    )));
    expect(find.byKey(const Key('qa-demo-open')), findsOneWidget);
    await tap(tester, 'd2-guest-sign-in');
    expect(find.byKey(const Key('d2-submit')), findsNothing);
    expect(find.byKey(const Key('qa-demo-open')), findsNothing);
  });
}
