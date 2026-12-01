import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../data/sat_bank.dart';
import '../../data/sat_model.dart';
import '../../domain/mistake_book.dart';
import '../../domain/sat_engine.dart';
import '../widgets/sat_runner.dart';

class DrillsPage extends StatefulWidget {
  const DrillsPage({super.key});

  @override
  State<DrillsPage> createState() => _DrillsPageState();
}

class _DrillsPageState extends State<DrillsPage> {
  List<SatQuestion>? _round;
  List<SatQuestion> _mistakes = const [];

  @override
  void initState() {
    super.initState();
    _loadMistakes();
  }

  Future<void> _loadMistakes() async {
    final m = await MistakeBook.load();
    if (mounted) setState(() => _mistakes = m);
  }

  String skillLabel(AppLocalizations l10n, SatSkill s) {
    switch (s) {
      case SatSkill.algebra:
        return l10n.skillAlgebra;
      case SatSkill.advanced:
        return l10n.skillAdvanced;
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
      case SatSkill.advanced:
        return Icons.superscript_outlined;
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
          onDone: (s, t) {
            setState(() => _round = null);
            _loadMistakes();
          },
        ),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.pickSkill,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.replay_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.reviewMistakes),
              subtitle: Text('${_mistakes.length} ${l10n.questionsCount}'),
              trailing: const Icon(Icons.chevron_right),
              enabled: _mistakes.isNotEmpty,
              onTap: () =>
                  setState(() => _round = _mistakes.reversed.take(10).toList()),
            ),
          ),
          for (final s in SatSkill.values)
            Card(
              child: ListTile(
                leading: Icon(_icon(s), color: theme.colorScheme.primary),
                title: Text(skillLabel(l10n, s)),
                subtitle: Text(
                  '${satBySkill(s).length} ${l10n.questionsCount}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _round = SatEngine.drill(s)),
              ),
            ),
        ],
      ),
    );
  }
}
