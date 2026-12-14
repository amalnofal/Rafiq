import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';

/// Look of an order status (label, colors, icon).
String orderStatusLabel(BuildContext context, OrderStatus status) =>
    switch (status) {
      OrderStatus.pending => context.l10n.pending,
      OrderStatus.confirmed => context.l10n.confirmed,
      OrderStatus.cancelled => context.l10n.orderCancelledStatus,
    };

Color orderStatusColor(OrderStatus status) => switch (status) {
  OrderStatus.pending => const Color(0xFFE87E41),
  OrderStatus.confirmed => const Color(0xFF34C759),
  OrderStatus.cancelled => const Color(0xFFE7000B),
};

Color orderStatusBackground(OrderStatus status, bool isDark) {
  final color = orderStatusColor(status);
  if (isDark) return color.withValues(alpha: 0.15);
  return switch (status) {
    OrderStatus.pending => const Color(0xFFFFF3EB),
    OrderStatus.confirmed => const Color(0xFFE0FBE8),
    OrderStatus.cancelled => const Color(0xFFFEF2F2),
  };
}

IconData orderStatusIcon(OrderStatus status) => switch (status) {
  OrderStatus.pending => Icons.access_time,
  OrderStatus.confirmed => Icons.check_circle_outline,
  OrderStatus.cancelled => Icons.cancel_outlined,
};
