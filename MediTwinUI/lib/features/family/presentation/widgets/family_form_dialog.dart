import 'package:flutter/material.dart';

typedef FamilyField = ({String label, String initial, TextInputType? type});

Future<T?> showFamilyForm<T>(
  BuildContext context, {
  required String title,
  required List<FamilyField> fields,
  required Future<T> Function(List<String>) submit,
}) => showDialog<T>(
  context: context,
  barrierDismissible: false,
  builder: (_) =>
      _FamilyFormDialog(title: title, fields: fields, submit: submit),
);

class _FamilyFormDialog<T> extends StatefulWidget {
  const _FamilyFormDialog({
    required this.title,
    required this.fields,
    required this.submit,
  });

  final String title;
  final List<FamilyField> fields;
  final Future<T> Function(List<String>) submit;

  @override
  State<_FamilyFormDialog<T>> createState() => _FamilyFormDialogState<T>();
}

class _FamilyFormDialogState<T> extends State<_FamilyFormDialog<T>> {
  final _form = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = widget.fields
        .map((field) => TextEditingController(text: field.initial))
        .toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await widget.submit(
        _controllers.map((c) => c.text.trim()).toList(),
      );
      if (mounted) Navigator.of(context).pop(result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.fields.length; i++)
              TextFormField(
                controller: _controllers[i],
                enabled: !_saving,
                keyboardType: widget.fields[i].type,
                decoration: InputDecoration(labelText: widget.fields[i].label),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Vui lòng nhập thông tin.'
                    : null,
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Đang gửi…' : 'Xác nhận'),
        ),
      ],
    ),
  );
}

Future<bool> confirmFamilyAction(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    ) ??
    false;

class FamilyLoadError extends StatelessWidget {
  const FamilyLoadError({super.key, required this.error, required this.retry});
  final Object error;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error.toString(), textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}
