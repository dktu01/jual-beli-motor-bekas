import 'package:material_ui/material_ui.dart';

import '../models/dealer_transaction.dart';
import '../models/motor.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'money_text.dart';
import 'motor_card.dart';

/// Baris transaksi: ikon jenis, judul, waktu, dan nominal (+/−).
class TransactionTile extends StatelessWidget {
  final DealerTransaction transaction;
  final Motor? motor;
  final VoidCallback? onTap;
  final bool fullDate;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.motor,
    this.onTap,
    this.fullDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSale = transaction.type == 'Jual';
    final accent = isSale ? AppColors.success : AppColors.primary;
    final background = isSale ? AppColors.successContainer : AppColors.primaryContainer;
    final date = parseIsoDate(transaction.date);
    final unitName = motor == null ? 'Motor' : motorDisplayName(motor!);
    final subtitle = date == null
        ? '-'
        : fullDate
            ? formatTanggalJam(date)
            : '${formatTanggalRelatif(date)} · ${formatJam(date)}';
    final amountStyle = TextStyle(
      fontFamily: AppTypography.body,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: isSale ? AppColors.success : AppColors.textPrimary,
      fontFeatures: AppTypography.tabularFigures,
    );

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: background, shape: BoxShape.circle),
            child: Icon(
              isSale ? Icons.sell_outlined : Icons.shopping_cart_outlined,
              size: 18,
              color: accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${isSale ? 'Penjualan' : 'Pembelian'} · $unitName',
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${isSale ? '+' : '-'}${rupiahCompact(transaction.amount)}',
            style: amountStyle,
          ),
        ],
      ),
    );
  }
}
