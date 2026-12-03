import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'parking_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.floor,
    required this.seat,
    required this.onFloorChanged,
    required this.onSeatChanged,
    required this.onMembership,
  });
  final String floor;
  final String seat;
  final ValueChanged<String> onFloorChanged;
  final ValueChanged<String> onSeatChanged;
  final VoidCallback onMembership;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _branch = '강남점';

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Expanded(
            child: Text(
              '주차 지도',
              style: TextStyle(fontSize: 23, letterSpacing: -.7),
            ),
          ),
          DropdownButton<String>(
            value: _branch,
            underline: const SizedBox.shrink(),
            icon: const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: ChagokColors.muted,
            ),
            style: const TextStyle(
              fontFamily: 'NotoSansKR',
              fontSize: 11,
              color: ChagokColors.muted,
            ),
            items: ['강남점', '판교점', '부산점']
                .map((name) => DropdownMenuItem(value: name, child: Text(name)))
                .toList(),
            onChanged: (value) => setState(() => _branch = value!),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          for (final (index, floor) in ['B1', 'B2', 'B3', 'B4'].indexed)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 3 ? 0 : 2),
                child: Material(
                  color: widget.floor == floor
                      ? ChagokColors.ink
                      : ChagokColors.soft,
                  child: InkWell(
                    key: ValueKey('floor-$floor'),
                    onTap: () => widget.onFloorChanged(floor),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        children: [
                          Text(
                            floor,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: widget.floor == floor
                                  ? Colors.white
                                  : ChagokColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${demoZoneAvailability[floor]!.reduce((a, b) => a + b)}면',
                            style: TextStyle(
                              fontSize: 9,
                              color: widget.floor == floor
                                  ? const Color(0xFFDAD3C7)
                                  : ChagokColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          for (final (index, zone) in ['A', 'B', 'C', 'D'].indexed)
            Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: widget.seat.startsWith(zone)
                      ? ChagokColors.greenLight
                      : ChagokColors.soft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.seat.startsWith(zone)
                        ? ChagokColors.green.withValues(alpha: .4)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$zone구역',
                      style: const TextStyle(
                        fontSize: 9,
                        color: ChagokColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${demoZoneAvailability[widget.floor]![index]} / 24',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 15),
      ParkingMap(
        floor: widget.floor,
        selectedSeat: widget.seat,
        onSelect: widget.onSeatChanged,
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: ChagokColors.ink,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '선택한 주차면',
              style: TextStyle(fontSize: 10, color: Color(0xFFBDB5A5)),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.floor}-${widget.seat}',
                    style: const TextStyle(
                      fontSize: 23,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C4C37),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '이용 가능',
                    style: TextStyle(fontSize: 9, color: Color(0xFFB8D5BD)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '엘리베이터와 가까운 자리에서 편안하게 시작하세요.',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFBDB5A5),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      TextButton.icon(
        onPressed: widget.onMembership,
        icon: const Icon(
          Icons.workspace_premium_outlined,
          size: 16,
          color: ChagokColors.gold,
        ),
        label: const Text('내 등급으로 이용 가능한 구역 보기'),
      ),
    ],
  );
}

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({
    super.key,
    required this.plate,
    required this.onBack,
  });
  final String plate;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PageHeader(title: '등급 전용 구역', onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            VipCard(plate: plate),
            const SizedBox(height: 20),
            const Text(
              '내 등급으로 이용 가능한 자리',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            const ParkingMap(
              floor: 'B1',
              vipOnly: true,
              showLegend: false,
              selectedSeat: '',
            ),
            const SizedBox(height: 22),
            const Text(
              '오늘 받을 수 있는 무료 주차',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 7),
            const _Benefit('VIP 기본', '3시간', active: true),
            const _Benefit('구매 30만원 이상', '+1시간', active: true),
            const _Benefit('구매 100만원 이상', '+2시간'),
            const SizedBox(height: 17),
            const Text(
              '구매 금액은 멤버십 결제 내역으로 자동 반영되며,\n출차 시 합산된 할인으로 정산됩니다.',
              style: TextStyle(
                fontSize: 10,
                color: ChagokColors.muted,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class VipCard extends StatelessWidget {
  const VipCard({super.key, required this.plate});
  final String plate;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: ChagokColors.ink,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -35,
          top: -35,
          child: Container(
            width: 146,
            height: 146,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: ChagokColors.gold.withValues(alpha: .25),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MEMBERSHIP',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 2.3,
                  color: ChagokColors.gold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'VIP',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 35,
                  color: ChagokColors.paper,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _CardField('등록 차량', plate)),
                  const Expanded(child: _CardField('기본 무료', '3시간')),
                  const Expanded(child: _CardField('이용 가능', 'B1·B2·주차장')),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CardField extends StatelessWidget {
  const _CardField(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 9, color: Color(0xFFB1A793)),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(fontSize: 10, color: ChagokColors.paper),
      ),
    ],
  );
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.label, this.value, {this.active = false});
  final String label;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Icon(
          active ? Icons.check_circle : Icons.circle,
          size: 19,
          color: active ? ChagokColors.green : ChagokColors.line,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: active ? ChagokColors.ink : ChagokColors.muted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: active ? ChagokColors.ink : ChagokColors.muted,
          ),
        ),
      ],
    ),
  );
}

class MovementScreen extends StatefulWidget {
  const MovementScreen({
    super.key,
    required this.plate,
    required this.onNearest,
    required this.onBack,
  });
  final String plate;
  final VoidCallback onNearest;
  final VoidCallback onBack;

  @override
  State<MovementScreen> createState() => _MovementScreenState();
}

class _MovementScreenState extends State<MovementScreen> {
  bool _moved = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PageHeader(title: '이동 요청', onBack: widget.onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                color: _moved ? ChagokColors.greenLight : ChagokColors.redLight,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _moved ? Icons.task_alt : Icons.warning_amber_rounded,
                        color: _moved ? ChagokColors.green : ChagokColors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _moved ? '이동 완료를 확인했어요' : '이동 요청을 기다리고 있어요',
                        style: TextStyle(
                          fontSize: 11,
                          color: _moved ? ChagokColors.green : ChagokColors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _moved
                        ? '안전하게 주차해주셔서\n감사합니다.'
                        : '고객님 차량이\nB2 C구역 통로에 주차되어 있어요.',
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.6,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 21),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.plate,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        '14:21 입차',
                        style: TextStyle(
                          fontSize: 10,
                          color: ChagokColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'CAM-B2-05  ·  14:21:07',
              style: TextStyle(
                fontSize: 9,
                color: ChagokColors.muted,
                letterSpacing: .8,
              ),
            ),
            const SizedBox(height: 10),
            _MovementDiagram(moved: _moved),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '받은 시간',
                    style: TextStyle(fontSize: 11, color: ChagokColors.muted),
                  ),
                ),
                Text(
                  _moved ? '이동 완료' : '안전한 주차를 부탁드려요',
                  style: TextStyle(
                    fontSize: 10,
                    color: _moved ? ChagokColors.green : ChagokColors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: _moved ? 1 : .45,
              minHeight: 3,
              backgroundColor: ChagokColors.line,
              color: _moved ? ChagokColors.green : ChagokColors.red,
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TimelinePoint('요청', true, _moved),
                _TimelinePoint('이동 요청', true, _moved),
                _TimelinePoint('주차 확인', _moved, _moved),
                _TimelinePoint('완료', _moved, _moved),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: ChagokColors.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: ChagokColors.green,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '가장 가까운 빈자리',
                      style: TextStyle(fontSize: 10, color: ChagokColors.muted),
                    ),
                  ),
                  Text('B2-C07 · 15m', style: TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onNearest,
                child: const Text('빈자리 안내'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _moved ? null : () => setState(() => _moved = true),
                child: Text(_moved ? '이동 완료' : '이동 완료했어요'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _MovementDiagram extends StatelessWidget {
  const _MovementDiagram({required this.moved});
  final bool moved;

  @override
  Widget build(BuildContext context) => Container(
    height: 130,
    decoration: BoxDecoration(
      color: ChagokColors.soft,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          left: 0,
          right: 0,
          top: 34,
          child: Divider(color: ChagokColors.line, thickness: 2),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 34,
          child: Divider(color: ChagokColors.line, thickness: 2),
        ),
        Container(
          width: 132,
          height: 64,
          decoration: BoxDecoration(
            color: ChagokColors.paper,
            border: Border.all(
              color: moved ? ChagokColors.green : ChagokColors.red,
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_car_outlined,
                size: 24,
                color: moved ? ChagokColors.green : ChagokColors.red,
              ),
              const SizedBox(height: 3),
              Text(
                moved ? '주차 확인 완료' : '통로 주차 감지',
                style: TextStyle(
                  fontSize: 9,
                  color: moved ? ChagokColors.green : ChagokColors.red,
                ),
              ),
            ],
          ),
        ),
        const Positioned(
          bottom: 7,
          right: 10,
          child: Text(
            'C구역 · 위치 미리보기',
            style: TextStyle(fontSize: 8, color: ChagokColors.muted),
          ),
        ),
      ],
    ),
  );
}

class _TimelinePoint extends StatelessWidget {
  const _TimelinePoint(this.label, this.active, this.complete);
  final String label;
  final bool active;
  final bool complete;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(
        Icons.circle,
        size: 8,
        color: active
            ? (complete ? ChagokColors.green : ChagokColors.red)
            : ChagokColors.line,
      ),
      const SizedBox(height: 6),
      Text(
        label,
        style: TextStyle(
          fontSize: 9,
          color: active ? ChagokColors.ink : ChagokColors.muted,
        ),
      ),
    ],
  );
}
