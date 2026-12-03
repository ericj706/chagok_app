import 'package:material_ui/material_ui.dart';

import 'design.dart';

enum SeatKind { available, occupied, vip, electric, selected }

const demoZoneAvailability = {
  'B1': [3, 3, 3, 3],
  'B2': [6, 7, 7, 9],
  'B3': [10, 10, 9, 10],
  'B4': [18, 18, 18, 18],
};

class ParkingMap extends StatelessWidget {
  const ParkingMap({
    super.key,
    this.floor = 'B2',
    this.selectedSeat = 'C07',
    this.onSelect,
    this.vipOnly = false,
    this.showLegend = true,
  });

  final String floor;
  final String selectedSeat;
  final ValueChanged<String>? onSelect;
  final bool vipOnly;
  final bool showLegend;

  SeatKind _kind(String zone, int index) {
    if (vipOnly) {
      final available =
          (zone == 'A' && (index == 1 || index == 4)) ||
          (zone == 'B' && index == 2);
      return available ? SeatKind.vip : SeatKind.occupied;
    }
    if ('$zone${(index + 1).toString().padLeft(2, '0')}' == selectedSeat) {
      return SeatKind.selected;
    }
    final zoneIndex = zone.codeUnitAt(0) - 'A'.codeUnitAt(0);
    final available = demoZoneAvailability[floor]![zoneIndex];
    if ((index * 7 + 6) % 24 >= available) {
      return SeatKind.occupied;
    }
    if (zone == 'A') return SeatKind.vip;
    if (zone == 'B') return SeatKind.electric;
    return SeatKind.available;
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: ChagokColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (vipOnly) ...[
          const Row(
            children: [
              Expanded(
                child: Text(
                  'B1 · VIP 라운지 직결',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '3면',
                style: TextStyle(fontSize: 11, color: ChagokColors.gold),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _zone('A')),
            const SizedBox(width: 16),
            Expanded(child: _zone('B')),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _zone('C')),
            const SizedBox(width: 16),
            Expanded(child: _zone('D')),
          ],
        ),
        if (showLegend) ...[
          const SizedBox(height: 14),
          const Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _Legend(ChagokColors.green, '빈자리'),
              _Legend(ChagokColors.gold, 'VIP'),
              _Legend(Color(0xFF8EA6A3), '전기차'),
              _Legend(Color(0xFFE7E4DC), '주차 중'),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _zone(String zone) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!vipOnly)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            'ZONE $zone',
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1,
              color: ChagokColors.muted,
            ),
          ),
        ),
      for (var row = 0; row < 3; row++) ...[
        if (row > 0) const SizedBox(height: 7),
        Row(
          children: [
            for (var col = 0; col < 8; col++)
              Expanded(child: _seat(zone, row * 8 + col)),
          ],
        ),
      ],
    ],
  );

  Widget _seat(String zone, int index) {
    final seat = '$zone${(index + 1).toString().padLeft(2, '0')}';
    final kind = _kind(zone, index);
    final color = switch (kind) {
      SeatKind.available => ChagokColors.green,
      SeatKind.occupied => const Color(0xFFE7E4DC),
      SeatKind.vip => ChagokColors.gold,
      SeatKind.electric => const Color(0xFF8EA6A3),
      SeatKind.selected => ChagokColors.red,
    };
    final canSelect = kind != SeatKind.occupied && onSelect != null;
    final label =
        '$floor-$seat ${kind == SeatKind.occupied ? '주차 중' : '이용 가능'}';
    return Semantics(
      label: label,
      button: canSelect,
      selected: kind == SeatKind.selected,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onTap: canSelect ? () => onSelect!(seat) : null,
          child: Container(
            key: ValueKey('seat-$floor-$seat'),
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(1.5),
              border: Border.all(color: color.withValues(alpha: .45)),
            ),
            child: kind == SeatKind.selected
                ? const Icon(Icons.check, size: 10, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(fontSize: 9, color: ChagokColors.muted),
      ),
    ],
  );
}
