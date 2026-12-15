import 'package:flutter/material.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';

// Duas seções de uma tela: empilhadas em pé, lado a lado com o aparelho
// deitado.
//
// - independentScroll: false -> não rola sozinho; a página põe o scroll em
//   volta (as duas colunas rolam juntas).
// - independentScroll: true -> ocupa a tela e cuida do scroll: único em pé e
//   um por coluna deitado. Precisa de altura definida (ex.: body do Scaffold).
class AdaptiveTwoPane extends StatelessWidget {
  const AdaptiveTwoPane({
    super.key,
    required this.start,
    required this.end,
    this.startFlex = 1,
    this.endFlex = 1,
    this.spacing = 16,
    this.independentScroll = false,
    this.padding = EdgeInsets.zero,
    this.sideAlignment = CrossAxisAlignment.start,
  });

  final Widget start;
  final Widget end;
  final int startFlex;
  final int endFlex;
  final double spacing;
  final bool independentScroll;
  final EdgeInsets padding;
  // Alinhamento vertical das colunas lado a lado (sem independentScroll)
  final CrossAxisAlignment sideAlignment;

  @override
  Widget build(BuildContext context) {
    if (!ResponsiveUtils.isLandscape(context)) {
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [start, SizedBox(height: spacing), end],
      );
      return independentScroll
          ? SingleChildScrollView(padding: padding, child: column)
          : Padding(padding: padding, child: column);
    }

    if (!independentScroll) {
      return Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: sideAlignment,
          children: [
            Expanded(flex: startFlex, child: start),
            SizedBox(width: spacing),
            Expanded(flex: endFlex, child: end),
          ],
        ),
      );
    }

    // O espaço entre as colunas fica dentro de cada scroll, para a barra de
    // rolagem não cobrir o conteúdo
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: startFlex,
          child: SingleChildScrollView(
            primary: false,
            padding: padding.copyWith(right: spacing / 2),
            child: start,
          ),
        ),
        Expanded(
          flex: endFlex,
          child: SingleChildScrollView(
            primary: false,
            padding: padding.copyWith(left: spacing / 2),
            child: end,
          ),
        ),
      ],
    );
  }
}
