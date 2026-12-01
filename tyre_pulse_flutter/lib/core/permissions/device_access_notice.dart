/// One honest message when the phone refuses the camera, photos or location.
///
/// Without this a refused permission looked like a dead button: the picker
/// threw, the caller swallowed it and nothing appeared. Android and iOS only
/// show their own question a limited number of times, so after that the one
/// useful thing the app can do is say so and open the right settings page.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

enum DeviceAccessIssue {
  camera,
  photos,
  cameraFailed,
  location,
  locationServiceOff,
}

/// The issue currently shown, or null. Written by the camera and location
/// readers; read by [DeviceAccessNoticeHost].
final ValueNotifier<DeviceAccessIssue?> deviceAccessIssue =
    ValueNotifier<DeviceAccessIssue?>(null);

/// The permission a picker error is about, or null for any other error.
DeviceAccessIssue? pickerPermissionIssue(Object error) {
  if (error is! PlatformException) return null;
  return switch (error.code) {
    'camera_access_denied' ||
    'camera_access_denied_without_prompt' ||
    'camera_access_restricted' =>
      DeviceAccessIssue.camera,
    'photo_access_denied' ||
    'photo_access_restricted' =>
      DeviceAccessIssue.photos,
    _ => null,
  };
}

/// [ImagePicker] that reports a refused permission. A refusal answers null,
/// which every caller already treats as "no photo", so no caller retries and
/// asks the phone again.
class NoticingImagePicker extends ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    try {
      return await super.pickImage(
        source: source,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality,
        preferredCameraDevice: preferredCameraDevice,
        requestFullMetadata: requestFullMetadata,
      );
    } on PlatformException catch (error) {
      final DeviceAccessIssue? issue = pickerPermissionIssue(error);
      if (issue == null) rethrow;
      deviceAccessIssue.value = issue;
      return null;
    }
  }
}

/// (title, body) for [issue] in the app's language.
(String, String) deviceAccessText(DeviceAccessIssue issue, String language) {
  final int i = switch (language) { 'ar' => 1, 'ur' => 2, _ => 0 };
  final List<(String, String)> text = switch (issue) {
    DeviceAccessIssue.camera => const <(String, String)>[
        (
          'Camera is not allowed',
          'Open Settings, allow Camera for Tyre Pulse, then try again.'
        ),
        (
          'الكاميرا غير مسموح بها',
          'افتح الإعدادات واسمح لتطبيق Tyre Pulse باستخدام الكاميرا ثم حاول مرة أخرى.'
        ),
        (
          'کیمرہ کی اجازت نہیں ہے',
          'سیٹنگز کھولیں، Tyre Pulse کو کیمرہ کی اجازت دیں، پھر دوبارہ کوشش کریں۔'
        ),
      ],
    DeviceAccessIssue.photos => const <(String, String)>[
        (
          'Photos are not allowed',
          'Open Settings, allow Photos for Tyre Pulse, then try again.'
        ),
        (
          'الصور غير مسموح بها',
          'افتح الإعدادات واسمح لتطبيق Tyre Pulse بالوصول إلى الصور ثم حاول مرة أخرى.'
        ),
        (
          'تصاویر کی اجازت نہیں ہے',
          'سیٹنگز کھولیں، Tyre Pulse کو تصاویر کی اجازت دیں، پھر دوبارہ کوشش کریں۔'
        ),
      ],
    DeviceAccessIssue.cameraFailed => const <(String, String)>[
        (
          'The photo was not taken',
          'Close other apps that use the camera, then try again.'
        ),
        (
          'لم يتم التقاط الصورة',
          'أغلق التطبيقات الأخرى التي تستخدم الكاميرا ثم حاول مرة أخرى.'
        ),
        (
          'تصویر نہیں لی گئی',
          'کیمرہ استعمال کرنے والی دوسری ایپس بند کریں، پھر دوبارہ کوشش کریں۔'
        ),
      ],
    DeviceAccessIssue.location => const <(String, String)>[
        (
          'Location is not allowed',
          'Open Settings and allow Location for Tyre Pulse while using the app.'
        ),
        (
          'الموقع غير مسموح به',
          'افتح الإعدادات واسمح لتطبيق Tyre Pulse باستخدام الموقع أثناء استخدام التطبيق.'
        ),
        (
          'لوکیشن کی اجازت نہیں ہے',
          'سیٹنگز کھولیں اور ایپ استعمال کرتے وقت Tyre Pulse کو لوکیشن کی اجازت دیں۔'
        ),
      ],
    DeviceAccessIssue.locationServiceOff => const <(String, String)>[
        (
          'Location is switched off',
          'Turn on location on this phone, then try again.'
        ),
        (
          'خدمة الموقع متوقفة',
          'شغّل خدمة الموقع في هذا الهاتف ثم حاول مرة أخرى.'
        ),
        ('لوکیشن بند ہے', 'اس فون میں لوکیشن آن کریں، پھر دوبارہ کوشش کریں۔'),
      ],
  };
  return text[i];
}

String _openSettingsLabel(String language) => switch (language) {
      'ar' => 'فتح الإعدادات',
      'ur' => 'سیٹنگز کھولیں',
      _ => 'Open Settings',
    };

String _closeLabel(String language) => switch (language) {
      'ar' => 'إغلاق',
      'ur' => 'بند کریں',
      _ => 'Close',
    };

/// How to get there by hand. A switched-off location service is a phone-wide
/// switch; a refused permission lives under this app.
String _openByHandText(DeviceAccessIssue issue, String language) {
  if (issue == DeviceAccessIssue.locationServiceOff) {
    return switch (language) {
      'ar' => 'تعذر فتح الإعدادات. افتح إعدادات الهاتف ثم الموقع وقم بتشغيله.',
      'ur' => 'سیٹنگز نہیں کھلیں۔ فون کی سیٹنگز میں لوکیشن کھول کر آن کریں۔',
      _ => 'Settings did not open. Open the phone Settings, then Location, '
          'and turn it on.',
    };
  }
  return switch (language) {
    'ar' =>
      'تعذر فتح الإعدادات. افتح إعدادات الهاتف واختر Tyre Pulse ثم الأذونات.',
    'ur' =>
      'سیٹنگز نہیں کھلیں۔ فون کی سیٹنگز میں Tyre Pulse کھول کر اجازت دیں۔',
    _ => 'Settings did not open. Open the phone Settings, find Tyre Pulse, '
        'then allow the permission.',
  };
}

/// Lays the message over whatever is on screen, including bottom sheets.
class DeviceAccessNoticeHost extends StatefulWidget {
  const DeviceAccessNoticeHost({
    required this.child,
    super.key,
    this.openAppSettings,
    this.openLocationSettings,
  });

  final Widget child;

  /// Replaced in tests; the phone's own settings pages otherwise.
  final Future<bool> Function()? openAppSettings;
  final Future<bool> Function()? openLocationSettings;

  @override
  State<DeviceAccessNoticeHost> createState() => _DeviceAccessNoticeHostState();
}

class _DeviceAccessNoticeHostState extends State<DeviceAccessNoticeHost> {
  /// The issue whose settings page could not be opened. Its message stays and
  /// says how to get there by hand.
  DeviceAccessIssue? _openFailedFor;

  Future<void> _open(DeviceAccessIssue issue) async {
    bool opened = false;
    try {
      opened = issue == DeviceAccessIssue.locationServiceOff
          ? await (widget.openLocationSettings ??
              Geolocator.openLocationSettings)()
          : await (widget.openAppSettings ?? Geolocator.openAppSettings)();
    } on Object {
      opened = false;
    }
    if (!mounted) return;
    if (opened) {
      _close();
    } else {
      setState(() => _openFailedFor = issue);
    }
  }

  void _close() {
    _openFailedFor = null;
    deviceAccessIssue.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        ValueListenableBuilder<DeviceAccessIssue?>(
          valueListenable: deviceAccessIssue,
          builder: (BuildContext context, DeviceAccessIssue? issue, _) {
            if (issue == null) return const SizedBox.shrink();
            final String language =
                Localizations.localeOf(context).languageCode;
            final (String title, String body) =
                deviceAccessText(issue, language);
            final ThemeData theme = Theme.of(context);
            return Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Material(
                    key: const Key('deviceAccessNotice'),
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    color: theme.colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(body, style: theme.textTheme.bodyMedium),
                          if (_openFailedFor == issue) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              _openByHandText(issue, language),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: theme.colorScheme.error),
                            ),
                          ],
                          OverflowBar(
                            alignment: MainAxisAlignment.end,
                            children: <Widget>[
                              TextButton(
                                onPressed: _close,
                                child: Text(_closeLabel(language)),
                              ),
                              if (issue != DeviceAccessIssue.cameraFailed)
                                TextButton(
                                  onPressed: () => _open(issue),
                                  child: Text(_openSettingsLabel(language)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
