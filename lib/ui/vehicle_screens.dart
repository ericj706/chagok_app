import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/parking_api.dart';
import '../state/app_controller.dart';
import 'design.dart';

class VehicleManagerScreen extends StatelessWidget {
  const VehicleManagerScreen({super.key, required this.controller});
  final AppController controller;

  Future<void> _edit(BuildContext context, [VehicleInfo? vehicle]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            VehicleFormScreen(controller: controller, vehicle: vehicle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Column(
          children: [
            PageHeader(title: '내 차량 관리', onBack: () => Navigator.pop(context)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    '등록한 차량 중 주차 위치를 확인할 차량을 선택하세요.',
                    style: TextStyle(fontSize: 12, color: ChagokColors.muted),
                  ),
                  const SizedBox(height: 20),
                  if (controller.vehicles.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Text('등록된 차량이 없습니다.'),
                    ),
                  for (final vehicle in controller.vehicles)
                    Card(
                      elevation: 0,
                      child: ListTile(
                        title: Text(vehicle.plate),
                        subtitle: Text(vehicle.description),
                        leading: Icon(
                          controller.selectedVehicleId == vehicle.id
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: ChagokColors.green,
                        ),
                        onTap: () => controller.selectVehicle(vehicle.id),
                        trailing: IconButton(
                          tooltip: '차량 정보 수정',
                          onPressed: () => _edit(context, vehicle),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _edit(context),
                    icon: const Icon(Icons.add),
                    label: const Text('차량 추가'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, required this.controller, this.vehicle});
  final AppController controller;
  final VehicleInfo? vehicle;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _plate = TextEditingController(text: widget.vehicle?.plate ?? '');
  late final _size = TextEditingController(text: widget.vehicle?.size ?? '승용');
  late bool _electric = widget.vehicle?.type == 'EV';
  bool _busy = false;
  bool _saved = false;
  String? _error;

  @override
  void dispose() {
    _plate.dispose();
    _size.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || (!_saved && !_form.currentState!.validate())) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!_saved) {
        await widget.controller.api.saveVehicle(
          vehicleId: widget.vehicle?.id,
          plate: _plate.text.trim(),
          size: _size.text.trim(),
          electric: _electric,
        );
        _saved = true;
      }
      // 저장 성공 후 목록 조회가 실패해도 차량을 중복 생성하지 않습니다.
      await widget.controller.refreshVehicles();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _error = _saved
              ? '차량 정보는 저장되었습니다. 목록을 다시 불러와주세요.'
              : error.message,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = '처리를 완료하지 못했습니다. 다시 시도해주세요.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          PageHeader(
            title: widget.vehicle == null ? '차량 등록' : '차량 정보 수정',
            onBack: _busy ? null : () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '내 차량을 등록하고\n주차 위치를 확인하세요.',
                      style: TextStyle(fontSize: 23, height: 1.5),
                    ),
                    const SizedBox(height: 28),
                    const FieldLabel('차량 번호'),
                    TextFormField(
                      key: const ValueKey('plate-number'),
                      controller: _plate,
                      enabled: !_busy && !_saved,
                      maxLength: 20,
                      decoration: const InputDecoration(
                        hintText: '예시 123가4567',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? '차량 번호를 입력해주세요.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel('차량 크기 · 차종'),
                    TextFormField(
                      controller: _size,
                      enabled: !_busy && !_saved,
                      maxLength: 50,
                      decoration: const InputDecoration(
                        hintText: '승용, SUV, 경차 등',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('전기차'),
                      value: _electric,
                      onChanged: _busy || _saved
                          ? null
                          : (value) => setState(() => _electric = value),
                    ),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ChagokColors.red,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(
                        _busy
                            ? '저장 중…'
                            : _saved
                            ? '목록 다시 불러오기'
                            : '저장하기',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
