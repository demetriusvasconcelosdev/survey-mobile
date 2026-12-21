import 'package:material_ui/material_ui.dart';
import '../application/surveys.dart';
import '../infrastructure/demo.dart';

class Access extends StatefulWidget {
  final Login? login;
  final ValueChanged<Surveys> enter;
  const Access(this.enter, this.login, {super.key});
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  final form = GlobalKey<FormState>();
  String email = '', password = '', name = '';
  bool signup = false, busy = false, failed = false;
  Widget field(
    String label,
    ValueChanged<String> change, {
    bool hide = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(label),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: change,
      obscureText: hide,
      autocorrect: !hide,
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return 'Required';
        }
        if (label == 'Email' && !v.contains('@')) {
          return 'Check your email';
        }
        if (label == 'Confirm password' && v != password) {
          return 'Passwords must match';
        }
        return null;
      },
    ),
  );
  Future<void> submit() async {
    if (!form.currentState!.validate()) {
      return;
    }
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final client = await widget.login!(
        email.trim(),
        password,
        name: signup ? name.trim() : null,
      );
      if (mounted) {
        widget.enter(client);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'One question.\nEvery voice.',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        if (widget.login != null) ...[
          if (signup) field('Name', (v) => name = v),
          field('Email', (v) => email = v),
          field('Password', (v) => password = v, hide: true),
          if (signup) field('Confirm password', (_) {}, hide: true),
          if (failed)
            const Text('Unable to sign in. Check your details and connection.'),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(signup ? 'Register' : 'Sign in'),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    signup = !signup;
                    failed = false;
                  }),
            child: Text(signup ? 'Back to login' : 'Create account'),
          ),
        ],
        const Text(
          'Practice with sample polls. Your responses reset when you leave.',
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: busy ? null : () => widget.enter(Practice()),
          child: const Text('Try the demo'),
        ),
      ],
    ),
  );
}
