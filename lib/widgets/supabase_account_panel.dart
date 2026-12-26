import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_campus_provider.dart';

class SupabaseAccountPanel extends StatefulWidget {
  const SupabaseAccountPanel({
    required this.backend,
    required this.email,
    required this.isCloudSynced,
    required this.initializationError,
    super.key,
  });

  final SupabaseCampusProvider? backend;
  final String? email;
  final bool isCloudSynced;
  final String? initializationError;

  @override
  State<SupabaseAccountPanel> createState() => _SupabaseAccountPanelState();
}

class _SupabaseAccountPanelState extends State<SupabaseAccountPanel> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isCreatingAccount = false;
  bool _isWorking = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final backend = widget.backend;
    if (backend == null) return;
    setState(() {
      _isWorking = true;
      _message = null;
      _messageIsError = false;
    });
    try {
      if (_isCreatingAccount) {
        final response = await backend.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (response.session == null && mounted) {
          setState(() {
            _message = 'Account created. Check your email to confirm it.';
          });
        }
      } else {
        await backend.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _message = 'Could not connect to Supabase: $error';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _signOut() async {
    final backend = widget.backend;
    if (backend == null) return;
    setState(() {
      _isWorking = true;
      _message = null;
      _messageIsError = false;
    });
    try {
      await backend.signOut();
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _message = 'Could not sign out: $error';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backend = widget.backend;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EBF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Supabase account & sync',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          if (backend == null) ...[
            Text(
              widget.initializationError ??
                  SupabaseCampusProvider.configurationError ??
                  'Supabase is not configured. Add SUPABASE_URL and '
                      'SUPABASE_PUBLISHABLE_KEY as build-time Dart defines, then '
                      'rebuild the app.',
              style: const TextStyle(
                color: Color(0xFF697087),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ] else if (widget.email != null) ...[
            Text(
              widget.initializationError ??
                  (widget.isCloudSynced
                      ? 'Connected. Your study tasks are saved to your private account.'
                      : 'Signed in. Loading your cloud tasks…'),
              style: TextStyle(
                color: widget.initializationError == null
                    ? const Color(0xFF697087)
                    : const Color(0xFFB42318),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.email!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton(
                  onPressed: _isWorking ? null : _signOut,
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ] else ...[
            Text(
              _isCreatingAccount
                  ? 'Create an account to keep your tasks synced.'
                  : 'Sign in to sync your tasks across devices.',
              style: const TextStyle(
                color: Color(0xFF697087),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isWorking ? null : _submit,
                    child: Text(
                      _isWorking
                          ? 'Please wait…'
                          : _isCreatingAccount
                          ? 'Create account'
                          : 'Sign in',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isWorking
                      ? null
                      : () => setState(() {
                          _isCreatingAccount = !_isCreatingAccount;
                          _message = null;
                          _messageIsError = false;
                        }),
                  child: Text(
                    _isCreatingAccount ? 'I have an account' : 'Create one',
                  ),
                ),
              ],
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 8),
            Text(
              _message!,
              style: TextStyle(
                color: _messageIsError
                    ? const Color(0xFFB42318)
                    : const Color(0xFF227A62),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
