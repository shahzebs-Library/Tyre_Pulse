import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tyre_pulse/core/permissions/device_access_notice.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_gps_source.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_gps_fix.dart';

const MethodChannel _picker = MethodChannel('plugins.flutter.io/image_picker');

void _pickerThrows(String code) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_picker, (MethodCall call) async {
    throw PlatformException(code: code);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => deviceAccessIssue.value = null);
  tearDown(() {
    deviceAccessIssue.value = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_picker, null);
  });

  test('a refused camera answers no photo and says why', () async {
    _pickerThrows('camera_access_denied');
    final XFile? photo =
        await NoticingImagePicker().pickImage(source: ImageSource.camera);
    expect(photo, isNull);
    expect(deviceAccessIssue.value, DeviceAccessIssue.camera);
  });

  test('refused photos are named as photos', () async {
    _pickerThrows('photo_access_denied');
    await NoticingImagePicker().pickImage(source: ImageSource.gallery);
    expect(deviceAccessIssue.value, DeviceAccessIssue.photos);
  });

  test('any other picker error still reaches the caller', () async {
    _pickerThrows('no_available_camera');
    await expectLater(
      NoticingImagePicker().pickImage(source: ImageSource.camera),
      throwsA(isA<PlatformException>()),
    );
    expect(deviceAccessIssue.value, isNull);
  });

  test('every issue has English, Arabic and Urdu words', () {
    for (final DeviceAccessIssue issue in DeviceAccessIssue.values) {
      final Set<String> titles = <String>{
        for (final String language in <String>['en', 'ar', 'ur'])
          deviceAccessText(issue, language).$1,
      };
      expect(titles, hasLength(3), reason: '$issue');
    }
  });

  Widget app(Locale locale, List<String> opened) => MaterialApp(
        locale: locale,
        supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (BuildContext context, Widget? child) =>
            DeviceAccessNoticeHost(
          openAppSettings: () async {
            opened.add('app');
            return true;
          },
          openLocationSettings: () async {
            opened.add('location');
            return true;
          },
          child: child!,
        ),
        home: const Scaffold(body: Text('screen')),
      );

  testWidgets('a refused permission offers the app settings', (
    WidgetTester tester,
  ) async {
    final List<String> opened = <String>[];
    await tester.pumpWidget(app(const Locale('en'), opened));
    expect(find.byKey(const Key('deviceAccessNotice')), findsNothing);

    deviceAccessIssue.value = DeviceAccessIssue.camera;
    await tester.pump();
    expect(find.text('Camera is not allowed'), findsOneWidget);
    await tester.tap(find.text('Open Settings'));
    await tester.pump();

    expect(opened, <String>['app']);
    expect(find.byKey(const Key('deviceAccessNotice')), findsNothing);
  });

  testWidgets('the message stays and explains when settings do not open', (
    WidgetTester tester,
  ) async {
    int calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            DeviceAccessNoticeHost(
          openAppSettings: () async {
            calls++;
            if (calls > 1) throw PlatformException(code: 'no_settings');
            return false;
          },
          child: child!,
        ),
        home: const Scaffold(body: Text('screen')),
      ),
    );
    deviceAccessIssue.value = DeviceAccessIssue.location;
    await tester.pump();
    for (int i = 0; i < 2; i++) {
      await tester.tap(find.text('Open Settings'));
      await tester.pump();
      expect(find.byKey(const Key('deviceAccessNotice')), findsOneWidget);
      expect(find.textContaining('find Tyre Pulse'), findsOneWidget);
    }
    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(find.byKey(const Key('deviceAccessNotice')), findsNothing);
  });

  test('a refused location asks once, then reports it', () async {
    const MethodChannel geo = MethodChannel('flutter.baseflow.com/geolocator');
    final List<String> asked = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(geo, (MethodCall call) async {
      asked.add(call.method);
      return switch (call.method) {
        'isLocationServiceEnabled' => true,
        'checkPermission' => 0, // denied
        'requestPermission' => 1, // denied for ever
        _ => null,
      };
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(geo, null),
    );

    final GpsCaptureResult result = await InspectionGpsSource().captureFix();

    expect(asked, contains('requestPermission'));
    expect(result.status, InspectionGpsStatus.unavailable);
    expect(deviceAccessIssue.value, DeviceAccessIssue.location);
  });

  testWidgets('switched-off location gives location steps by hand', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            DeviceAccessNoticeHost(
          openLocationSettings: () async => false,
          child: child!,
        ),
        home: const Scaffold(body: Text('screen')),
      ),
    );
    deviceAccessIssue.value = DeviceAccessIssue.locationServiceOff;
    await tester.pump();
    await tester.tap(find.text('Open Settings'));
    await tester.pump();
    expect(find.textContaining('then Location'), findsOneWidget);
    expect(find.textContaining('find Tyre Pulse'), findsNothing);
  });

  testWidgets('location switched off opens the location settings', (
    WidgetTester tester,
  ) async {
    final List<String> opened = <String>[];
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const Locale('ar'), opened));
    deviceAccessIssue.value = DeviceAccessIssue.locationServiceOff;
    await tester.pump();
    expect(find.text('خدمة الموقع متوقفة'), findsOneWidget);
    await tester.tap(find.text('فتح الإعدادات'));
    await tester.pump();
    expect(opened, <String>['location']);
    expect(tester.takeException(), isNull);
  });
}
