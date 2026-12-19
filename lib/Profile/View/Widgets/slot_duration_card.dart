import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SlotDurationCard extends StatefulWidget {
  final int? slotDuration;
  final Future<void> Function(int)? onChanged;

  const SlotDurationCard({super.key, this.slotDuration, this.onChanged});

  @override
  State<SlotDurationCard> createState() => _SlotDurationCardState();
}

class _SlotDurationCardState extends State<SlotDurationCard> {
  bool _isSaving = false;

  Future<void> _changeDuration() async {
    if (_isSaving || widget.onChanged == null) return;

    final minutes = await showDialog<int>(
      context: context,
      builder: (_) => _SlotDurationDialog(initialDuration: widget.slotDuration),
    );

    if (!mounted || minutes == null || minutes == widget.slotDuration) return;
    final onChanged = widget.onChanged;
    if (onChanged == null) return;

    setState(() => _isSaving = true);
    try {
      await onChanged(minutes);
      if (mounted) {
        AppSnackBar.success(context, "Slot duration updated");
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(
          context,
          "Could not update slot duration. Try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: color.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  color: color.onPrimaryContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  "Slot duration",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color.onPrimaryContainer,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: widget.slotDuration == null
                      ? Text(
                          "Not available",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: color.onPrimaryContainer,
                          ),
                        )
                      : RichText(
                          text: TextSpan(
                            style: TextStyle(color: color.onPrimaryContainer),
                            children: [
                              TextSpan(
                                text: "${widget.slotDuration}",
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const TextSpan(
                                text: " minutes",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          textScaler: MediaQuery.textScalerOf(context),
                        ),
                ),
                TextButton(
                  onPressed: _isSaving || widget.onChanged == null
                      ? null
                      : _changeDuration,
                  style: TextButton.styleFrom(
                    foregroundColor: color.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Change"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotDurationDialog extends StatefulWidget {
  final int? initialDuration;
  const _SlotDurationDialog({required this.initialDuration});

  @override
  State<_SlotDurationDialog> createState() => _SlotDurationDialogState();
}

class _SlotDurationDialogState extends State<_SlotDurationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialDuration?.toString() ?? "",
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return AlertDialog(
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      scrollable: true,
      title: Text(
        "Slot duration",
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: "Enter minutes",
            prefixIcon: Icon(Icons.schedule_outlined),
            suffixText: "min",
            helperText: "Minimum 5 minutes",
          ),
          validator: (value) {
            final minutes = int.tryParse(value?.trim() ?? "");
            if (minutes == null || minutes < 5) {
              return "Enter at least 5 minutes";
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(100, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text("Save"),
        ),
      ],
    );
  }
}
