import 'package:flutter/material.dart';

/// Kolom kata sandi dengan tombol tampilkan/sembunyikan.
class KolomSandi extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const KolomSandi({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  State<KolomSandi> createState() => _KolomSandiState();
}

class _KolomSandiState extends State<KolomSandi> {
  bool _tersembunyi = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _tersembunyi,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _tersembunyi ? 'Tampilkan' : 'Sembunyikan',
          icon: Icon(_tersembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _tersembunyi = !_tersembunyi),
        ),
      ),
    );
  }
}
