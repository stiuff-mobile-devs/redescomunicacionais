import 'package:flutter/material.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';

// Centraliza o conteúdo e limita a largura, para telas simples não esticarem
// com o aparelho deitado. Em telas estreitas não muda nada.
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveUtils.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
