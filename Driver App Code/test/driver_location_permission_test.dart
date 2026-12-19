import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:stackfood_multivendor_driver/feature/profile/domain/repositories/profile_repository_interface.dart';
import 'package:stackfood_multivendor_driver/feature/profile/domain/services/profile_service.dart';

class _UnusedProfileRepository implements ProfileRepositoryInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter.baseflow.com/geolocator');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'while-in-use permission allows the driver to continue online',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'checkPermission');
        return LocationPermission.whileInUse.index;
      });
      final service = ProfileService(
        profileRepositoryInterface: _UnusedProfileRepository(),
      );
      var proceeded = false;

      await service.checkPermission(() => proceeded = true);

      expect(proceeded, isTrue);
    },
  );
}
