import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../../../core/config/iap_config.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/theme/app_colors.dart';

/// Premium paywall: monthly / yearly / lifetime cards + restore.
/// Fully functional UI; actual purchases activate once the RevenueCat
/// API keys are ingested (IAPConfig.iapEnabled).
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  List<StoreProduct> _products = [];
  String _selectedId = IAPConfig.yearlyId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final products = await PremiumService.loadProducts();
    if (mounted) setState(() => _products = products);
  }

  StoreProduct? _find(String id) {
    for (final p in _products) {
      if (p.identifier == id) return p;
    }
    return null;
  }

  Future<void> _buy() async {
    final product = _find(_selectedId);
    if (product == null) {
      _toast(AppLocalizations.of(context)!.storeUnavailable);
      return;
    }
    setState(() => _busy = true);
    final ok = await PremiumService.purchase(product);
    if (mounted) {
      setState(() => _busy = false);
      if (ok) {
        await ref.read(premiumStateProvider.notifier).setPremium(true);
        if (mounted) Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await PremiumService.restore();
    if (mounted) {
      setState(() => _busy = false);
      if (ok) {
        await ref.read(premiumStateProvider.notifier).setPremium(true);
        if (mounted) Navigator.of(context).pop(true);
      } else {
        _toast(AppLocalizations.of(context)!.nothingToRestore);
      }
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isPremium = ref.watch(premiumStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.upgradeToPremium,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.premiumFeatures,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _FeatureRow(icon: Icons.workspace_premium, text: l10n.adFree),
          _FeatureRow(
            icon: Icons.table_chart_outlined,
            text: l10n.fullBreakdownFeature,
          ),
          _FeatureRow(
            icon: Icons.favorite_outline,
            text: l10n.supportDevFeature,
          ),
          const SizedBox(height: 24),
          if (isPremium)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.premiumActive,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.positive,
                    fontSize: 16,
                  ),
                ),
              ),
            )
          else ...[
            _PlanCard(
              id: IAPConfig.weeklyId,
              title: l10n.premiumWeekly,
              price: _find(IAPConfig.weeklyId)?.priceString ?? r'$1.99',
              selected: _selectedId == IAPConfig.weeklyId,
              onTap: () => setState(() => _selectedId = IAPConfig.weeklyId),
            ),
            _PlanCard(
              id: IAPConfig.monthlyId,
              title: l10n.premiumMonthly,
              price: _find(IAPConfig.monthlyId)?.priceString ?? r'$2.99',
              selected: _selectedId == IAPConfig.monthlyId,
              onTap: () => setState(() => _selectedId = IAPConfig.monthlyId),
            ),
            _PlanCard(
              id: IAPConfig.yearlyId,
              title: l10n.premiumYearly,
              price: _find(IAPConfig.yearlyId)?.priceString ?? r'$19.99',
              badge: l10n.bestValue,
              selected: _selectedId == IAPConfig.yearlyId,
              onTap: () => setState(() => _selectedId = IAPConfig.yearlyId),
            ),
            _PlanCard(
              id: IAPConfig.lifetimeId,
              title: l10n.premiumLifetime,
              price: _find(IAPConfig.lifetimeId)?.priceString ?? r'$39.99',
              selected: _selectedId == IAPConfig.lifetimeId,
              onTap: () => setState(() => _selectedId = IAPConfig.lifetimeId),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _busy ? null : _buy,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.subscribe,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(l10n.restorePurchases),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String id;
  final String title;
  final String price;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.id,
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : Colors.grey.withValues(alpha: 0.3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? theme.colorScheme.primary : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
