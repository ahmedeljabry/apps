import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stackfood_multivendor_driver/api/api_client.dart';
import 'package:stackfood_multivendor_driver/feature/auth/domain/repositories/auth_repository.dart';
import 'package:stackfood_multivendor_driver/util/app_constants.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient(SharedPreferences preferences)
    : super(appBaseUrl: AppConstants.baseUrl, sharedPreferences: preferences);

  final phones = <String>[];
  final responses = <Response>[];

  @override
  Future<Response> postData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
    bool handleError = true,
  }) async {
    expect(uri, AppConstants.loginUri);
    expect(handleError, false);
    phones.add(body['phone'] as String);
    return responses.removeAt(0);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_FakeApiClient> client() async {
    SharedPreferences.setMockInitialValues({});
    return _FakeApiClient(await SharedPreferences.getInstance());
  }

  test('uses local Algerian phone for backend driver login', () async {
    final api = await client();
    api.responses.add(const Response(statusCode: 200, body: {'token': 'test'}));
    final result = await AuthRepository(
      apiClient: api,
      sharedPreferences: api.sharedPreferences,
    ).login('+213776139210', 'example-password');

    expect(result.statusCode, 200);
    expect(api.phones, ['0776139210']);
  });

  test('retries international format for legacy driver records', () async {
    final api = await client();
    api.responses.addAll([
      const Response(
        statusCode: 401,
        body: {
          'errors': [
            {'code': 'auth-001'},
          ],
        },
      ),
      const Response(statusCode: 200, body: {'token': 'test'}),
    ]);
    final result = await AuthRepository(
      apiClient: api,
      sharedPreferences: api.sharedPreferences,
    ).login('0776139210', 'example-password');

    expect(result.statusCode, 200);
    expect(api.phones, ['0776139210', '+213776139210']);
  });
}
