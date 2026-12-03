import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'dialogs.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _loginId = TextEditingController(text: 'hyunwook@mail.com');
  final _password = TextEditingController(text: 'chagok123!');
  bool _obscure = true;

  @override
  void dispose() {
    _loginId.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (_form.currentState!.validate()) widget.onLogin();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 64).clamp(0, double.infinity),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 36),
                  const Brand(),
                  const SizedBox(height: 10),
                  const Text(
                    '쇼핑 시간엔, 주차 걱정 말고.\n주차의 순간을 차곡차곡 편하게.',
                    style: TextStyle(
                      fontSize: 12,
                      color: ChagokColors.muted,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 58),
                  Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('아이디 (이메일)'),
                        TextFormField(
                          controller: _loginId,
                          key: const ValueKey('login-id'),
                          style: const TextStyle(fontSize: 13),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: '아이디를 입력해주세요',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? '아이디를 입력해주세요.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        const FieldLabel('비밀번호'),
                        TextFormField(
                          controller: _password,
                          key: const ValueKey('login-password'),
                          obscureText: _obscure,
                          style: const TextStyle(fontSize: 13),
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _login(),
                          decoration: InputDecoration(
                            hintText: '비밀번호를 입력해주세요',
                            suffixIcon: IconButton(
                              tooltip: _obscure ? '비밀번호 보기' : '비밀번호 숨기기',
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 17,
                                color: ChagokColors.muted,
                              ),
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? '비밀번호를 입력해주세요.'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _login,
                          child: const Text('로그인'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    '도착 전에\n자리를 먼저\n확인하세요.',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                      letterSpacing: -1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: widget.onRegister,
                        child: const Text('회원가입'),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '·',
                        style: TextStyle(color: ChagokColors.muted),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => openChagokDialog(
                          context,
                          const AccountHelpDialog(),
                        ),
                        child: const Text('아이디 · 비밀번호 찾기'),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                children: [
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '멤버십 번호가 기억나지 않아도',
                          style: TextStyle(
                            fontSize: 10,
                            color: ChagokColors.muted,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: widget.onRegister,
                    child: const Text('멤버십 간편 로그인'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onBack,
    required this.onRegistered,
  });
  final VoidCallback onBack;
  final void Function(String plate, String type) onRegistered;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _plate = TextEditingController(text: '123가 4567');
  final _form = GlobalKey<FormState>();
  String _type = 'SUV';
  String? _document;

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final document = await openChagokDialog<String>(
      context,
      const RegistrationDocumentDialog(),
    );
    if (mounted && document != null) setState(() => _document = document);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        PageHeader(title: '회원가입', onBack: widget.onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    _Step('1. 계정'),
                    _Step('2. 본인 인증'),
                    _Step('3. 차량 등록', active: true),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  '차량 번호를 등록하면\n입차 시 자동으로 인식돼요',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1.5,
                    letterSpacing: -.8,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '한 번만 등록하고 편리하게 이용하세요.\n등록한 차량은 MY에서 관리할 수 있어요.',
                  style: TextStyle(
                    fontSize: 11,
                    color: ChagokColors.muted,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: 30),
                const FieldLabel('차량 번호'),
                Form(
                  key: _form,
                  child: TextFormField(
                    controller: _plate,
                    key: const ValueKey('plate-number'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 19),
                    ),
                    validator: (value) =>
                        RegExp(r'^\d{2,3}[가-힣]\s?\d{4}$')
                            .hasMatch((value ?? '').trim())
                        ? null
                        : '차량 번호를 확인해주세요. 예시 123가 4567',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final type in ['승용', 'SUV', '전기차', '경차'])
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: type == '경차' ? 0 : 7),
                          child: ChoiceChip(
                            label: Center(child: Text(type)),
                            selected: _type == type,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _type = type),
                            selectedColor: ChagokColors.ink,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              color: _type == type
                                  ? Colors.white
                                  : ChagokColors.ink,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                            side: const BorderSide(color: ChagokColors.line),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: ChagokColors.goldLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: ChagokColors.gold,
                        radius: 20,
                        child: Icon(
                          Icons.workspace_premium_outlined,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '연동된 멤버십',
                              style: TextStyle(
                                fontSize: 10,
                                color: ChagokColors.gold,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'VIP · 김차곡님',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check,
                        size: 17,
                        color: ChagokColors.green,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _attach,
                  icon: Icon(
                    _document == null ? Icons.add : Icons.check,
                    size: 16,
                  ),
                  label: Text(
                    _document ?? '자동차등록증 첨부 (선택)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) {
                widget.onRegistered(_plate.text.trim(), _type);
              }
            },
            child: const Text('등록 신청하기'),
          ),
        ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.label, {this.active = false});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: active ? ChagokColors.ink : ChagokColors.line,
            width: active ? 2 : 1,
          ),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: active ? ChagokColors.ink : ChagokColors.muted,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    ),
  );
}
