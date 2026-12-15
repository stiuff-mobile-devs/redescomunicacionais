import 'dart:math' as math;

import 'package:flutter/material.dart';

// Grade que escolhe o número de colunas pela largura disponível (não pela
// tela: funciona também ao lado do menu fixo ou dentro de uma folha).
//
// Não rola sozinha: use dentro de um ListView/SingleChildScrollView.
// - minItemWidth: largura mínima de cada item
// - minColumns: colunas garantidas mesmo em telas estreitas
// - itemHeight: altura fixa; recebe a largura do item (ex.: (w) => w para
//   quadrado). Sem ela, cada item usa a própria altura.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    super.key,
    required this.children,
    required this.minItemWidth,
    this.minColumns = 1,
    this.spacing = 12,
    this.itemHeight,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int minColumns;
  final double spacing;
  final double Function(double itemWidth)? itemHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int columns = math.max(
          minColumns,
          ((width + spacing) / (minItemWidth + spacing)).floor(),
        );
        final double itemWidth = (width - spacing * (columns - 1)) / columns;
        final double? height = itemHeight?.call(itemWidth);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int row = 0; row < children.length; row += columns) ...[
              if (row > 0) SizedBox(height: spacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = row; i < row + columns; i++) ...[
                    if (i > row) SizedBox(width: spacing),
                    Expanded(
                      // Última linha incompleta: mantém a largura dos itens
                      child: i < children.length
                          ? SizedBox(height: height, child: children[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
