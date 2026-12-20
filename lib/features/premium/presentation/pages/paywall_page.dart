import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../../../core/config/app_routes.dart';
import '../../../../core/config/iap_config.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';

/// Study-challenge paywall. Closing the first paywall immediately shows
/// the student-discount offer with the real discount products; closing
/// that goes home. Prices come only from the store: when no product
/// loads, the page says plans are unavailable instead of inventing one.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});
  final bool discount;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  List<StoreProduct> _products = [];
  String? _selectedId;
  bool _busy = false;
  bool _loaded = false;

  List<String> get _ids =>
      widget.discount ? IAPConfig.discountIds : IAPConfig.planIds;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final products = await PremiumService.loadProducts();
    if (!mounted) return;
    setState(() {
      _products = products;
      _loaded = true;
      final available = _ids.where((id) => _find(id) != null).toList();
      _selectedId = available.contains(IAPConfig.yearlyId)
          ? IAPConfig.yearlyId
          : (available.isEmpty ? null : available.first);
    });
  }

  StoreProduct? _find(String id) {
    final storeId = IAPConfig.storeId(id);
    for (final p in _products) {
      if (p.identifier == storeId ||
          p.identifier.startsWith('$storeId:')) {
        return p;
      }
    }
    return null;
  }

  void _close() {
    if (widget.discount) {
      context.go(AppRoutes.home);
    } else {
      context.go('${AppRoutes.paywall}?offer=discount');
    }
  }

  Future<void> _buy() async {
    final id = _selectedId;
    final product = id == null ? null : _find(id);
    if (product == null) {
      _toast(AppLocalizations.of(context)!.plansUnavailable);
      return;
    }
    setState(() => _busy = true);
    final ok = await PremiumService.purchase(product);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      await ref.read(premiumStateProvider.notifier).setPremium(true);
      if (mounted) context.go(AppRoutes.home);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await PremiumService.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      await ref.read(premiumStateProvider.notifier).setPremium(true);
      if (mounted) context.go(AppRoutes.home);
    } else {
      _toast(AppLocalizations.of(context)!.nothingToRestore);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  String _planTitle(AppLocalizations l10n, String id) => switch (id) {
        IAPConfig.weeklyId => l10n.premiumWeekly,
        IAPConfig.monthlyId => l10n.premiumMonthly,
        IAPConfig.yearlyId => l10n.premiumYearly,
        IAPConfig.discountYearlyId => l10n.premiumYearly,
        _ => l10n.premiumLifetime,
      };

  String _planPeriod(AppLocalizations l10n, String id) => switch (id) {
        IAPConfig.weeklyId => l10n.perWeek,
        IAPConfig.monthlyId => l10n.perMonth,
        IAPConfig.yearlyId => l10n.perYear,
        IAPConfig.discountYearlyId => l10n.perYear,
        _ => l10n.oneTime,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isPremium = ref.watch(premiumStateProvider);
    final available = _ids.where((id) => _find(id) != null).toList();

    return Scaffold(
      body: NotebookBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('paywall-close'),
                    icon: const Icon(Icons.close, size: 28),
                    onPressed: _close,
                  ),
                  const Spacer(),
                  StickerChip(
                    text: widget.discount ? l10n.bestValue : 'PRO',
                    icon: Icons.star,
                    color: widget.discount
                        ? AppColors.coral
                        : AppColors.sunny,
                  ),
                ],
              ),
              const Center(child: CapPencilArt(size: 150)),
              const SizedBox(height: 10),
              Text(
                widget.discount ? l10n.discountTitle : l10n.paywallTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.discount ? l10n.discountSub : l10n.paywallSub,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),
              StickerCard(
                color: AppColors.sunnySoft,
                tilt: -0.008,
                child: Column(
                  children: [
                    _Feature(icon: Icons.lock_open, text: l10n.allOpenPro),
                    _Feature(icon: Icons.favorite, text: l10n.noAdsPro),
                    _Feature(
                        icon: Icons.lightbulb, text: l10n.freeSolutions),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (isPremium)
                StickerCard(
                  child: Text(
                    l10n.premiumActive,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                )
              else if (_loaded && available.isEmpty)
                StickerCard(
                  child: Text(
                    l10n.plansUnavailable,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                )
              else
                for (final id in _ids)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PlanSticker(
                      title: _planTitle(l10n, id),
                      period: _planPeriod(l10n, id),
                      price: _find(id)?.priceString,
                      badge: id == IAPConfig.yearlyId ? l10n.bestValue : null,
                      selected: _selectedId == id,
                      onTap: _find(id) == null
                          ? null
                          : () => setState(() => _selectedId = id),
                    ),
                  ),
              const SizedBox(height: 6),
              if (!isPremium) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy || _selectedId == null ? null : _buy,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.subscribe),
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : _restore,
                  child: Text(l10n.restorePurchases),
                ),
                TextButton(
                  onPressed: _close,
                  child: Text(l10n.closeOffer),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                l10n.disclaimer,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: AppColors.violet, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanSticker extends StatelessWidget {
  const _PlanSticker({
    required this.title,
    required this.period,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String period;
  final String? price;
  final String? badge;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StickerCard(
      color: selected ? AppColors.violetSoft : null,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: AppColors.violet,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      StickerChip(text: badge!),
                    ],
                  ],
                ),
                Text(period, style: const TextStyle(color: AppColors.inkSoft)),
              ],
            ),
          ),
          Text(
            price ?? '—',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.violetDeep,
            ),
          ),
        ],
      ),
    );
  }
}
