import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'dialogs.dart';
import 'parking_screens.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.plate,
    required this.vehicleType,
    required this.onLogout,
    required this.onRegister,
  });
  final String plate;
  final String vehicleType;
  final VoidCallback onLogout;
  final VoidCallback onRegister;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 1;
  String _floor = 'B2';
  String _seat = 'C07';

  Future<void> _nearest() async {
    final confirmed = await openChagokDialog<bool>(
      context,
      const NearestSeatDialog(),
    );
    if (mounted && confirmed == true) {
      setState(() {
        _floor = 'B2';
        _seat = 'C04';
        _tab = 1;
      });
    }
  }

  Future<void> _settlement() async {
    final confirmed = await openChagokDialog<bool>(
      context,
      SettlementDialog(plate: widget.plate),
    );
    if (mounted && confirmed == true) showNotice(context, '예시 정산 내역을 확인했어요.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _tab,
        children: [
          MembershipScreen(
            plate: widget.plate,
            onBack: () => setState(() => _tab = 1),
          ),
          MapScreen(
            floor: _floor,
            seat: _seat,
            onFloorChanged: (floor) => setState(() {
              _floor = floor;
              _seat = 'C07';
            }),
            onSeatChanged: (seat) => setState(() => _seat = seat),
            onMembership: () => setState(() => _tab = 0),
          ),
          _FindCarScreen(
            plate: widget.plate,
            onFind: () => setState(() {
              _floor = 'B2';
              _seat = 'C07';
              _tab = 1;
            }),
          ),
          MovementScreen(
            plate: widget.plate,
            onNearest: _nearest,
            onBack: () => setState(() => _tab = 1),
          ),
          _MyScreen(
            plate: widget.plate,
            vehicleType: widget.vehicleType,
            onSettlement: _settlement,
            onRegister: widget.onRegister,
            onLogout: widget.onLogout,
            onMembership: () => setState(() => _tab = 0),
          ),
        ],
      ),
    ),
    bottomNavigationBar: _BottomNav(
      selected: _tab,
      onSelected: (tab) => setState(() => _tab = tab),
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: ChagokColors.paper,
      border: Border(top: BorderSide(color: ChagokColors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            for (final (index, item) in const [
              (Icons.home_outlined, '홈'),
              (Icons.map_outlined, '주차 지도'),
              (Icons.document_scanner_outlined, 'AI 인식'),
              (Icons.notifications_none_rounded, '알림'),
              (Icons.person_outline, 'MY'),
            ].indexed)
              Expanded(
                child: Semantics(
                  selected: index == selected,
                  button: true,
                  child: InkWell(
                    key: ValueKey('nav-$index'),
                    onTap: () => onSelected(index),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.$1,
                            size: 22,
                            color: index == selected
                                ? ChagokColors.ink
                                : ChagokColors.muted,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.$2,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: index == selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: index == selected
                                  ? ChagokColors.ink
                                  : ChagokColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _FindCarScreen extends StatelessWidget {
  const _FindCarScreen({required this.plate, required this.onFind});
  final String plate;
  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Text('내 차 찾기', style: TextStyle(fontSize: 23)),
      const SizedBox(height: 10),
      const Text(
        '등록한 차량의 주차 위치를 확인하세요.',
        style: TextStyle(fontSize: 12, color: ChagokColors.muted),
      ),
      const SizedBox(height: 28),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: ChagokColors.line),
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          children: [
            const Icon(
              Icons.document_scanner_outlined,
              size: 66,
              color: ChagokColors.gold,
            ),
            const SizedBox(height: 28),
            Text(plate, style: const TextStyle(fontSize: 25, letterSpacing: 2)),
            const SizedBox(height: 10),
            const Text(
              'B2 · C구역 · C07',
              style: TextStyle(fontSize: 13, color: ChagokColors.muted),
            ),
            const SizedBox(height: 30),
            FilledButton(onPressed: onFind, child: const Text('내 차 위치 보기')),
          ],
        ),
      ),
    ],
  );
}

class _MyScreen extends StatelessWidget {
  const _MyScreen({
    required this.plate,
    required this.vehicleType,
    required this.onSettlement,
    required this.onRegister,
    required this.onLogout,
    required this.onMembership,
  });
  final String plate;
  final String vehicleType;
  final VoidCallback onSettlement;
  final VoidCallback onRegister;
  final VoidCallback onLogout;
  final VoidCallback onMembership;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Text('MY', style: TextStyle(fontSize: 23)),
      const SizedBox(height: 23),
      const Text('김차곡님, 반가워요.', style: TextStyle(fontSize: 19)),
      const SizedBox(height: 18),
      VipCard(plate: plate),
      const SizedBox(height: 24),
      DetailRow('등록한 차량', '$plate · $vehicleType'),
      const SizedBox(height: 16),
      _MenuRow(Icons.receipt_long_outlined, '영수증 주차 정산', onSettlement),
      _MenuRow(Icons.workspace_premium_outlined, '등급 전용 구역', onMembership),
      _MenuRow(Icons.directions_car_outlined, '차량 등록 · 변경', onRegister),
      const SizedBox(height: 24),
      OutlinedButton(onPressed: onLogout, child: const Text('로그아웃')),
    ],
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, size: 21, color: ChagokColors.muted),
    title: Text(label, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(
      Icons.chevron_right,
      size: 18,
      color: ChagokColors.muted,
    ),
    onTap: onTap,
  );
}
