import 'package:flutter/material.dart';

/// Área segura do `body` de telas empilhadas (fora do shell).
///
/// O topo fica com a AppBar. A base só é protegida quando há inset lateral
/// (Duo), para não mudar o layout do iPhone convencional em retrato.
class SafeAreaPushed extends StatelessWidget {
  const SafeAreaPushed({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return SafeArea(
      top: false,
      bottom: padding.left > 0 || padding.right > 0,
      child: child,
    );
  }
}
