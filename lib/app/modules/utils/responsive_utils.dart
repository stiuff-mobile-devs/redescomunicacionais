import 'package:flutter/material.dart';

// Regra única de responsividade do app: aparelho deitado (tablet ou celular)
// usa o layout horizontal; em pé, o vertical.
//
// As telas não devem ser escritas duas vezes. Cada seção é montada uma vez e
// posicionada por AdaptiveTwoPane (duas colunas), AdaptiveGrid (grade) ou
// MaxWidthBox (conteúdo centralizado), em utils/widgets.
class ResponsiveUtils {
  ResponsiveUtils._();

  // Largura máxima de telas simples, com uma coluna só
  static const double maxContentWidth = 720;

  // Usa o tamanho da tela, que não muda com o teclado aberto (o
  // OrientationBuilder usa o espaço livre e mudaria o layout ao digitar)
  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  // Largura do menu fixo da Home no layout horizontal
  static double menuWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 0.28).clamp(220.0, 280.0);

  // Texto de leitura longa: maior em tablets
  static double readingTextSize(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600 ? 18.0 : 16.0;
}
