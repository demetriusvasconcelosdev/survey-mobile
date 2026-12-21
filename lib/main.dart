import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'application/surveys.dart';
import 'infrastructure/api.dart';
import 'ui/access.dart';
import 'ui/board.dart';

void main() {
  const base = String.fromEnvironment('SURVEY_API');
  runApp(Pulse(login: base.isEmpty ? null : Api.login(base, http.Client())));
}

class Pulse extends StatefulWidget {
  final Login? login;
  const Pulse({super.key, this.login});
  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> {
  Surveys? session;
  bool expired = false;
  void leave([bool timeout = false]) => setState(() {
    session = null;
    expired = timeout;
  });
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pulse',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
    home: Scaffold(
      appBar: AppBar(
        title: const Text('Pulse'),
        actions: [
          if (session != null)
            TextButton(onPressed: () => leave(), child: const Text('Sign out')),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: session == null
                  ? Column(
                      children: [
                        if (expired)
                          const Text('Session expired. Please sign in.'),
                        Access(
                          (value) => setState(() => session = value),
                          widget.login,
                        ),
                      ],
                    )
                  : Board(session!, () => leave(true)),
            ),
          ),
        ),
      ),
    ),
  );
}
