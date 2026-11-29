import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Required on the main/home screen: double-tap back to exit.
class DoubleBackToCloseWrapper extends StatefulWidget {
  final Widget child;
  final String message;
  const DoubleBackToCloseWrapper({
    super.key,
    required this.child,
    required this.message,
  });

  @override
  State<DoubleBackToCloseWrapper> createState() =>
      _DoubleBackToCloseWrapperState();
}

class _DoubleBackToCloseWrapperState extends State<DoubleBackToCloseWrapper> {
  DateTime? _lastBackPress;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.message),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: widget.child,
    );
  }
}
