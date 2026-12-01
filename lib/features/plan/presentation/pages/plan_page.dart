import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final ms = p.getInt('sat_test_date');
      if (ms != null) {
        setState(() => _date = DateTime.fromMillisecondsSinceEpoch(ms));
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 60)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d == null) return;
    final p = await SharedPreferences.getInstance();
    p.setInt('sat_test_date', d.millisecondsSinceEpoch);
    setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final weeks = _date == null
        ? 0
        : (_date!.difference(DateTime.now()).inDays / 7).ceil();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                Icons.event_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.testDate),
              subtitle: Text(
                _date == null
                    ? l10n.noTestDate
                    : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')} · $weeks ${l10n.weeksLeftLabel}',
              ),
              trailing: TextButton(
                onPressed: _pickDate,
                child: Text(l10n.setDate),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_date != null) ...[
            Text(
              l10n.weeklyFocus,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            for (final (i, focus) in [
              l10n.planMath,
              l10n.planVocab,
              l10n.planModule,
              l10n.planReview,
            ].indexed)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(focus),
                ),
              ),
          ] else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.planHint, style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}
