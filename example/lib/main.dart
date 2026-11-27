import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:native_interop_demo/native_interop_demo.dart' as native;

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native Interop Demo',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  static const _channel = MethodChannel('demo/add_one');
  static const _iterations = 10000;

  final _textController = TextEditingController(text: 'Flutter 3.50 is out');
  late final Future<int> _slowSum = native.sumAsync(3, 4);

  String _benchmark = 'Tap "Run" to compare.';
  bool _running = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _runBenchmark() async {
    setState(() => _running = true);

    // 1. Direct FFI call: synchronous, no serialization, no thread hop.
    final ffiWatch = Stopwatch()..start();
    var v = 0;
    for (var i = 0; i < _iterations; i++) {
      v = native.addOne(v);
    }
    ffiWatch.stop();

    // 2. Platform channel: async, args encoded, handled on the platform thread.
    String channelResult;
    try {
      final chWatch = Stopwatch()..start();
      var c = 0;
      for (var i = 0; i < _iterations; i++) {
        c = (await _channel.invokeMethod<int>('addOne', c))!;
      }
      chWatch.stop();
      final speedup = chWatch.elapsedMicroseconds / ffiWatch.elapsedMicroseconds;
      channelResult =
          'Channel: ${_perCall(chWatch)} per call (result $c)\n'
          'FFI is ~${speedup.toStringAsFixed(0)}x faster';
    } on MissingPluginException {
      channelResult = 'Channel: not implemented on this platform';
    }

    setState(() {
      _running = false;
      _benchmark =
          '$_iterations calls each\n'
          'FFI: ${_perCall(ffiWatch)} per call (result $v)\n'
          '$channelResult';
    });
  }

  String _perCall(Stopwatch w) =>
      '${(w.elapsedMicroseconds / _iterations).toStringAsFixed(3)} µs';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter 3.50 · Native Interop')),
      body: ListView(
        padding: const .all(16),
        children: [
          _Section(
            title: '1. Simple call',
            code: 'native.sum(1, 2)',
            child: Text('= ${native.sum(1, 2)}'),
          ),
          _Section(
            title: '2. Blocking call on a helper isolate',
            code: 'await native.sumAsync(3, 4)  // C sleeps 5 s',
            child: FutureBuilder<int>(
              future: _slowSum,
              builder: (_, snap) => Text(
                snap.hasData ? '= ${snap.data}' : 'running… (UI stays smooth)',
              ),
            ),
          ),
          _Section(
            title: '3. C struct passed by value',
            code: 'native.distance((0, 0), (3, 4))',
            child: Text('= ${native.distance((0, 0), (3, 4))}'),
          ),
          _Section(
            title: '4. Dart String → const char*',
            code: 'native.countVowels(text)',
            child: Column(
              crossAxisAlignment: .start,
              children: [
                TextField(
                  controller: _textController,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Text('= ${native.countVowels(_textController.text)} vowels'),
              ],
            ),
          ),
          _Section(
            title: '5. FFI vs platform channel',
            code: 'native.addOne(v)  vs  channel.invokeMethod("addOne", v)',
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(_benchmark),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _running ? null : _runBenchmark,
                  child: Text(_running ? 'Running…' : 'Run'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.code, required this.child});

  final String title;
  final String code;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const .only(bottom: 12),
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              code,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
