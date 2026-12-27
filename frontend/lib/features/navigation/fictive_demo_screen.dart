import 'dart:convert';
import 'package:flutter/material.dart';

const demoKey = 'iamina.qa.guest.fictive.v1';
const demoLabels = ['Bienvenue', 'Decouverte', 'A revoir'];

abstract interface class DemoStore {
  String? read();
  void write(String? value);
}

class DemoState {
  final String? current;
  final String? previous;
  const DemoState({this.current, this.previous});

  factory DemoState.decode(String? raw) {
    if (raw == null) return const DemoState();
    if (raw.length > 256) throw const FormatException('Demo record too large');
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> || data.length != 3 ||
        data['version'] != 1 || !data.containsKey('current') ||
        !data.containsKey('previous')) {
      throw const FormatException('Invalid demo record');
    }
    String? parse(Object? value) {
      if (value == null) return null;
      if (value is String && demoLabels.contains(value)) return value;
      throw const FormatException('Invalid demo label');
    }
    return DemoState(current: parse(data['current']),
        previous: parse(data['previous']));
  }

  String encode() => jsonEncode({
    'version': 1, 'current': current, 'previous': previous,
  });
  DemoState choose(String label) {
    if (!demoLabels.contains(label)) throw const FormatException('Invalid label');
    return DemoState(current: label, previous: current);
  }
  DemoState remove() => DemoState(previous: current);
  DemoState restore() => DemoState(current: previous);
}

class FictiveDemoScreen extends StatefulWidget {
  final DemoStore store;
  const FictiveDemoScreen({super.key, required this.store});
  @override
  State<FictiveDemoScreen> createState() => _FictiveDemoScreenState();
}

class _FictiveDemoScreenState extends State<FictiveDemoScreen> {
  DemoState _state = const DemoState();
  bool _available = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    try {
      _state = DemoState.decode(widget.store.read());
      _available = true;
    } catch (_) {
      _error = 'Stockage fictif illisible ou indisponible. Aucune modification.';
    }
  }

  void _commit(DemoState next, {bool reset = false}) {
    if (!_available) return;
    try {
      widget.store.write(reset ? null : next.encode());
      final actual = DemoState.decode(widget.store.read());
      if (actual.encode() != next.encode()) {
        throw const FormatException('Verification locale non confirmee');
      }
      setState(() { _state = actual; _error = null; });
    } catch (_) {
      setState(() {
        _available = false;
        _error = 'Enregistrement local non confirme. Fermez puis rouvrez la demo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('IAMINA QA - Demo fictive')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Text('Exercice non clinique. Aucune donnee personnelle, aucun compte.'),
      Text(_available ? (_state.current ?? 'Aucune carte fictive') : 'Stockage non confirme',
          key: const Key('qa-demo-current')),
      if (_error != null) Text(_error!, key: const Key('qa-demo-error')),
      for (final label in demoLabels)
        OutlinedButton(key: ValueKey('qa-demo-$label'),
          onPressed: _available && _state.current != label ? () => _commit(_state.choose(label)) : null,
          child: Text(label)),
      OutlinedButton(key: const Key('qa-demo-delete'),
        onPressed: _available && _state.current != null ? () => _commit(_state.remove()) : null,
        child: const Text('Supprimer la carte')),
      OutlinedButton(key: const Key('qa-demo-restore'),
        onPressed: _available && _state.current == null && _state.previous != null
            ? () => _commit(_state.restore()) : null,
        child: const Text('Restaurer la carte')),
      OutlinedButton(key: const Key('qa-demo-reset'),
        onPressed: _available ? () => _commit(const DemoState(), reset: true) : null,
        child: const Text('Effacer uniquement cette demo')),
    ]),
  );
}
