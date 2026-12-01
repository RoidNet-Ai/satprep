import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../data/sat_model.dart';
import '../../domain/sat_engine.dart';
import '../widgets/sat_runner.dart';

class ModulePage extends StatefulWidget {
  const ModulePage({super.key});

  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  List<SatQuestion>? _stage1;
  List<SatQuestion>? _stage2;
  int? _score1;
  int? _score2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (_stage1 != null) {
      return SafeArea(
        child: SatRunner(
          questions: _stage1!,
          showTimer: true,
          onDone: (s, t) => setState(() {
            _score1 = s;
            _stage1 = null;
            _stage2 = SatEngine.moduleStage2(s * 100 / t >= 70);
          }),
        ),
      );
    }
    if (_stage2 != null) {
      return SafeArea(
        child: SatRunner(
          questions: _stage2!,
          showTimer: true,
          onDone: (s, t) => setState(() {
            _score2 = s;
            _stage2 = null;
          }),
        ),
      );
    }

    if (_score1 != null && _score2 != null) {
      final frac = (_score1! + _score2!) / 18;
      final band = SatEngine.scoreBand(frac);
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  '${_score1! + _score2!}/18',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.scoreEstimate}: $band',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.scoreDisclaimer,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => setState(() {
                    _score1 = null;
                    _score2 = null;
                  }),
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.retryModule),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.alt_route, size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                l10n.moduleTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.moduleSub,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () =>
                    setState(() => _stage1 = SatEngine.moduleStage1()),
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.startModule),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
