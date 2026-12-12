import 'package:flutter/material.dart';

import '../../widgets/rating_stars.dart';
import '../../widgets/state_panels.dart';

/// Rating + comment form. Validates required fields before calling
/// [onSubmit]; clears itself when the view model reports success.
class ReviewForm extends StatefulWidget {
  const ReviewForm({
    super.key,
    required this.onSubmit,
    required this.isSubmitting,
    this.submitError,
  });

  /// Returns true when the review was saved.
  final Future<bool> Function(int rating, String comment) onSubmit;
  final bool isSubmitting;
  final String? submitError;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  static const int _minLength = 5;
  static const int _maxLength = 500;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _commentController = TextEditingController();
  int _rating = 0;
  bool _showRatingError = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String? _validateComment(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Please write a short review';
    if (text.length < _minLength) {
      return 'Please write at least $_minLength characters';
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final commentValid = _formKey.currentState?.validate() ?? false;
    final ratingValid = _rating > 0;
    setState(() => _showRatingError = !ratingValid);
    if (!commentValid || !ratingValid) return;

    final saved = await widget.onSubmit(
      _rating,
      _commentController.text.trim(),
    );
    if (!mounted || !saved) return;

    _commentController.clear();
    setState(() {
      _rating = 0;
      _showRatingError = false;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Thanks! Your review was posted.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final error = widget.submitError;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rate this place', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              StarRatingInput(
                value: _rating,
                enabled: !widget.isSubmitting,
                onChanged: (value) => setState(() {
                  _rating = value;
                  _showRatingError = false;
                }),
              ),
              if (_showRatingError)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    'Please choose a rating from 1 to 5 stars',
                    style: textTheme.bodySmall?.copyWith(color: scheme.error),
                  ),
                ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _commentController,
                enabled: !widget.isSubmitting,
                minLines: 3,
                maxLines: 6,
                maxLength: _maxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Your review',
                  hintText: 'Is it quiet? Wi-Fi? Plugs? Good for groups?',
                  alignLabelWithHint: true,
                ),
                validator: _validateComment,
              ),
              if (error != null && error.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                InlineMessage(message: error),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.isSubmitting ? null : _submit,
                  icon: widget.isSubmitting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    widget.isSubmitting ? 'Posting…' : 'Post review',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
