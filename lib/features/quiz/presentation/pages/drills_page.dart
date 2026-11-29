import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../data/sat_bank.dart';
import '../../data/sat_model.dart';
import '../../domain/sat_engine.dart';
import '../widgets/sat_runner.dart';

class DrillsPage extends StatefulWidget {
  const DrillsPage({super.key});

  @override
  State<DrillsPage> createState() => _DrillsPageState();
}

class _DrillsPageState extends State<DrillsPage> {
  List<SatQuestion>? _round;

  String skillLabel(AppLocalizations l10n, SatSkill s) {
    switch (s) {
      case SatSkill.algebra:
        return l10n.skillAlgebra;
      case SatSkill.data:
        return l10n.skillData;
      case SatSkill.geometry:
        return l10n.skillGeometry;
    }
  }

  IconData _icon(SatSkill s) {
    switch (s) {
      case SatSkill.algebra:
        return Icons.functions_outlined;
      case SatSkill.data:
        return Icons.bar_chart_outlined;
      case SatSkill.geometry:
        return Icons.change_history_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (_round != null) {
      return SafeArea(
        child: SatRunner(
          questions: _round!,
          onDone: (s, t) => setState(() => _round = null),
        ),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.pickSkill,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final s in SatSkill.values)
            Card(
              child: ListTile(
                leading: Icon(_icon(s), color: theme.colorScheme.primary),
                title: Text(skillLabel(l10n, s)),
                subtitle: Text(
                    '${satBySkill(s).length} ${l10n.questionsCount}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _round = SatEngine.drill(s)),
              ),
            ),
        ],
      ),
    );
  }
}
