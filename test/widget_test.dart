import 'package:chagok_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Compact phone supports every tab and movement confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.widgetWithText(FilledButton, '로그인'));
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pumpAndSettle();
    for (final tab in [0, 1, 2, 3, 4]) {
      await tester.tap(find.byKey(ValueKey('nav-$tab')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byKey(const ValueKey('nav-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이동 완료했어요'));
    await tester.pumpAndSettle();
    expect(find.text('이동 완료를 확인했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Preview validates login and navigates between parking screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byKey(const ValueKey('login-id')), '');
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pump();
    expect(find.text('아이디를 입력해주세요.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('login-id')),
      'preview@mail.com',
    );
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pumpAndSettle();
    expect(find.text('B2-C07'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('floor-B3')));
    await tester.pumpAndSettle();
    expect(find.text('B3-C07'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-0')));
    await tester.pumpAndSettle();
    expect(find.text('등급 전용 구역'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('빈자리 안내'));
    await tester.pumpAndSettle();
    expect(find.text('B2-C04'), findsOneWidget);
    await tester.tap(find.text('지도에서 보기'));
    await tester.pumpAndSettle();
    expect(find.text('B2-C04'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Vehicle registration keeps the selected plate in the preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.widgetWithText(TextButton, '회원가입'));
    await tester.tap(find.widgetWithText(TextButton, '회원가입'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('plate-number')),
      '12나 3456',
    );
    await tester.tap(find.text('자동차등록증 첨부 (선택)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('예시 파일 선택'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('첨부 완료'));
    await tester.pumpAndSettle();
    expect(find.text('자동차등록증_예시.pdf'), findsOneWidget);
    await tester.tap(find.text('등록 신청하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-4')));
    await tester.pumpAndSettle();
    expect(find.text('12나 3456'), findsOneWidget);
    await tester.tap(find.text('영수증 주차 정산'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DEMO-1234');
    await tester.tap(find.text('예시 영수증 적용'));
    await tester.pumpAndSettle();
    expect(find.text('5,000원'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
