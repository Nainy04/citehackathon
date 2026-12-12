import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shows one-off view-model feedback (`message`, `info`) as a SnackBar and
/// clears it afterwards, as agreed with Person A.
class SnackListener extends StatefulWidget {
  const SnackListener({super.key, required this.messages, required this.child});

  final List<RxnString> messages;
  final Widget child;

  @override
  State<SnackListener> createState() => _SnackListenerState();
}

class _SnackListenerState extends State<SnackListener> {
  final List<Worker> _workers = <Worker>[];

  @override
  void initState() {
    super.initState();
    for (final source in widget.messages) {
      _workers.add(ever<String?>(source, (value) => _show(source, value)));
    }
  }

  void _show(RxnString source, String? value) {
    if (!mounted || value == null || value.trim().isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
    source.value = null;
  }

  @override
  void dispose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
