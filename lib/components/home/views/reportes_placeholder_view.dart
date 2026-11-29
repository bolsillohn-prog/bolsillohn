import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/tema.dart';


class ReportesPlaceholderView extends StatelessWidget {
  const ReportesPlaceholderView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                Text('Reportes', style: Theme.of(context).appBarTheme.titleTextStyle),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bar_chart_rounded, size: 46, color: context.surfaceColors.mutedInk),
                  const SizedBox(height: 14),
                  const Text('Próximamente', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                    'Los reportes aun no disponibles',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
