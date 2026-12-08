import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/parking_api.dart';
import 'design.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    required this.api,
    required this.onBack,
    required this.onRegistered,
  });
  final ParkingApi api;
  final VoidCallback onBack;
  final ValueChanged<String> onRegistered;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_id, _password, _confirm, _name, _phone]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.signup(
        loginId: _id.text.trim(),
        password: _password.text,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      );
      if (mounted) widget.onRegistered(_id.text.trim());
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = '회원가입을 완료하지 못했습니다. 다시 시도해주세요.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String key, {
    bool password = false,
    int? maxLength,
    bool required = true,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        TextFormField(
          key: ValueKey(key),
          controller: controller,
          enabled: !_busy,
          obscureText: password,
          maxLength: maxLength,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(counterText: ''),
          validator:
              validator ??
              (value) => required && (value == null || value.trim().isEmpty)
                  ? '$label 항목을 입력해주세요.'
                  : null,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        PageHeader(title: '회원가입', onBack: _busy ? null : widget.onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '차곡과 함께\n편안한 주차를 시작하세요.',
                    style: TextStyle(fontSize: 23, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '차량은 로그인 후 MY에서 여러 대 등록할 수 있어요.',
                    style: TextStyle(fontSize: 11, color: ChagokColors.muted),
                  ),
                  const SizedBox(height: 28),
                  _field('이름', _name, 'signup-name', maxLength: 30),
                  _field('아이디', _id, 'signup-id', maxLength: 50),
                  _field(
                    '비밀번호',
                    _password,
                    'signup-password',
                    password: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '비밀번호를 입력해주세요.';
                      }
                      if (utf8.encode(value).length > 72) {
                        return '비밀번호는 영문 기준 72자 이내로 입력해주세요.';
                      }
                      return null;
                    },
                  ),
                  _field(
                    '비밀번호 확인',
                    _confirm,
                    'signup-confirm',
                    password: true,
                    validator: (value) =>
                        value != _password.text ? '비밀번호가 일치하지 않습니다.' : null,
                  ),
                  _field(
                    '전화번호 (선택)',
                    _phone,
                    'signup-phone',
                    maxLength: 20,
                    required: false,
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
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? '가입 중…' : '회원가입 완료'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
