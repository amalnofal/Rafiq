import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';
import 'package:rafiq/core/constants/status_palette.dart';

/// Look of an order status (label, colors, icon).
String orderStatusLabel(BuildContext context, OrderStatus status) =>
    switch (status) {
      OrderStatus.pending => context.l10n.pending,
      OrderStatus.confirmed => context.l10n.confirmed,
      OrderStatus.cancelled => context.l10n.orderCancelledStatus,
    };

StatusTone _tone(OrderStatus status) => switch (status) {
  OrderStatus.pending => StatusPalette.pending,
  OrderStatus.confirmed => StatusPalette.completed,
  OrderStatus.cancelled => StatusPalette.cancelled,
};

Color orderStatusColor(OrderStatus status) => _tone(status).color;

Color orderStatusBackground(OrderStatus status, bool isDark) =>
    _tone(status).background(isDark);

IconData orderStatusIcon(OrderStatus status) => switch (status) {
  OrderStatus.pending => Icons.access_time,
  OrderStatus.confirmed => Icons.check_circle_outline,
  OrderStatus.cancelled => Icons.cancel_outlined,
};
