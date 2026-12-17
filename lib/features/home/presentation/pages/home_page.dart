import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../../../core/ads/banner_ad_bar.dart';
import '../../../../core/ads/fullscreen_ads.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/double_back_to_close.dart';
import '../../../../core/widgets/notebook.dart';
import '../../../plan/presentation/pages/plan_page.dart';
import '../../../quiz/presentation/pages/drills_page.dart';
import '../../../quiz/presentation/pages/module_page.dart';
import '../../../vocab/presentation/pages/vocab_page.dart';

/// Campus shell: quest map / word cards / timed module / study plan.
/// A slim sticker bottom bar (60dp) with the banner directly above it;
/// the banner collapses to nothing until an ad actually loads.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pro = ref.watch(premiumStateProvider);
    FullScreenAds.premium = pro;
    FullScreenAds.canShowAppOpen = () => _index == 0;

    final pages = [
      const DrillsPage(),
      const VocabPage(),
      const ModulePage(),
      const PlanPage(),
    ];
    final labels = [l10n.tabMap, l10n.tabVocab, l10n.tabModule, l10n.tabPlan];
    final icons = [
      Icons.map,
      Icons.style,
      Icons.timer,
      Icons.event_note,
    ];

    return DoubleBackToCloseWrapper(
      message: l10n.pressBackAgainToExit,
      child: Scaffold(
        body: NotebookBackground(
          child: IndexedStack(index: _index, children: pages),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BannerAdBar(),
            Container(
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.violetDeep,
                border: Border(
                  top: BorderSide(color: AppColors.ink, width: 2),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _index = i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _index == i
                                      ? AppColors.sunny
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Icon(
                                  icons[i],
                                  size: 21,
                                  color: _index == i
                                      ? AppColors.ink
                                      : Colors.white70,
                                ),
                              ),
                              Text(
                                labels[i],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _index == i
                                      ? AppColors.sunny
                                      : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: _index == 0
            ? FloatingActionButton.small(
                backgroundColor: AppColors.sunny,
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.ink, width: 2),
                ),
                onPressed: () => context.push(AppRoutes.settings),
                child: const Icon(Icons.settings),
              )
            : null,
      ),
    );
  }
}

