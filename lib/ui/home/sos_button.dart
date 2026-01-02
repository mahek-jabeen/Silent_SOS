import 'package:flutter/material.dart';

class BigSOSButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool loading;
  const BigSOSButton(
      {super.key, required this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Colors.red.shade200, blurRadius: 16, spreadRadius: 4),
          ],
        ),
        alignment: Alignment.center,
        child: loading
            ? const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 3))
            : const Text('SOS',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900)),
      ),
    );
  }
}
