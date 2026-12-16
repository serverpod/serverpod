// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';

const _borderRadius = BorderRadius.all(Radius.circular(12));

class GreetingsScreen extends StatefulWidget {
  final Future<void> Function()? onSignOut;
  const GreetingsScreen({super.key, this.onSignOut});

  @override
  State<GreetingsScreen> createState() => _GreetingsScreenState();
}

class _GreetingsScreenState extends State<GreetingsScreen> {
  /// Holds the last result or null if no result exists yet.
  String? _resultMessage;

  /// Holds the last error message that we've received from the server or null
  /// if no error exists yet.
  String? _errorMessage;

  bool _isLoading = false;

  final _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  /// Calls the `hello` method of the `greeting` endpoint. Will set either the
  /// `_resultMessage` or `_errorMessage` field, depending on if the call
  /// is successful.
  void _callHello() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    String? resultMessage;
    String? errorMessage;
    try {
      final result = await client.greeting.hello(_textEditingController.text);
      resultMessage = result.message;
    } catch (e) {
      errorMessage = '$e';
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _resultMessage = resultMessage;
      _errorMessage = errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Try your server', style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Type any name and your server will reply with a greeting.',
          style: textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textEditingController,
                onSubmitted: (_) => _callHello(),
                decoration: const InputDecoration(
                  hintText: 'Any name',
                  border: OutlineInputBorder(borderRadius: _borderRadius),
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: _isLoading ? null : _callHello,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 56),
                shape: const RoundedRectangleBorder(
                  borderRadius: _borderRadius,
                ),
              ),
              child: const Text('Say hello'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ResultDisplay(
          resultMessage: _resultMessage,
          errorMessage: _errorMessage,
        ),
        if (widget.onSignOut != null) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Text('You are signed in.')),
              TextButton(
                onPressed: widget.onSignOut,
                child: const Text('Sign out'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// ResultDisplays shows the result of the call. Either the returned result
/// from the `example.greeting` endpoint method or an error message.
class ResultDisplay extends StatelessWidget {
  final String? resultMessage;
  final String? errorMessage;

  const ResultDisplay({super.key, this.resultMessage, this.errorMessage});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    String text;
    Color backgroundColor;
    Color foregroundColor;
    if (errorMessage != null) {
      backgroundColor = colors.errorContainer;
      foregroundColor = colors.onErrorContainer;
      text =
          'The call to your server failed. Check that the server is running, '
          'then try again.\n\n$errorMessage';
    } else if (resultMessage != null) {
      backgroundColor = colors.primaryContainer;
      foregroundColor = colors.onPrimaryContainer;
      text = resultMessage!;
    } else {
      backgroundColor = colors.surfaceContainer;
      foregroundColor = colors.onSurfaceVariant;
      text = "Your server's reply will appear here.";
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: _borderRadius,
      ),
      child: Text(text, style: TextStyle(color: foregroundColor)),
    );
  }
}
