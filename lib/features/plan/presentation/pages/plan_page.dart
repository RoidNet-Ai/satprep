import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';

/// Study plan as a notebook checklist: pick the test date, then follow
/// the weekly focus stickers.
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
      if (ms != null && mounted) {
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
    final weeks = _date == null
        ? 0
        : (_date!.difference(DateTime.now()).inDays / 7).ceil();

    return NotebookBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            StickerChip(text: l10n.tabPlan, icon: Icons.event_note),
            const SizedBox(height: 12),
            Text(
              l10n.testDate,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            StickerCard(
              color: AppColors.sunnySoft,
              tilt: -0.008,
              child: Row(
                children: [
                  const Icon(Icons.event, color: AppColors.violet, size: 34),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _date == null
                          ? l10n.noTestDate
                          : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')} · $weeks ${l10n.weeksLeftLabel}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: _pickDate,
                    child: Text(l10n.setDate),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_date != null) ...[
              Text(
                l10n.weeklyFocus,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final (i, focus) in [
                l10n.planMath,
                l10n.planVocab,
                l10n.planModule,
                l10n.planReview,
              ].indexed)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: 12,
                    left: i.isEven ? 0 : 26,
                    right: i.isEven ? 26 : 0,
                  ),
                  child: StickerCard(
                    tilt: i.isEven ? -0.01 : 0.01,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.violet,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.ink, width: 2),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            focus,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ] else
              StickerCard(
                child: Text(
                  l10n.planHint,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
