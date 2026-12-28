// Release builds talk to the API over HTTPS only; debug builds may use the
// developer's machine over plain HTTP.
import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/core/api/api_config.dart';

void main() {
  String resolve(String url, {bool debug = false, bool allowHttp = false}) =>
      ApiConfig.resolveBaseUrl(
          fromBuild: url, debug: debug, android: true, allowHttp: allowHttp);

  test('debug builds default to the local backend', () {
    expect(resolve('', debug: true), 'http://10.0.2.2:8000');
    expect(
        resolve('http://localhost:8000', debug: true), 'http://localhost:8000');
  });

  test('release builds need an https address', () {
    expect(resolve('https://api.example.com'), 'https://api.example.com');
    expect(() => resolve('http://api.example.com'), throwsStateError);
    expect(() => resolve(''), throwsStateError);
  });

  test('a deliberate override allows http for a local release test', () {
    expect(resolve('http://localhost:8000', allowHttp: true),
        'http://localhost:8000');
  });

  test('a store build offers only Google sign-in', () {
    SignInExtra extra(String url, {bool debug = false, bool test = false}) =>
        ApiConfig.resolveSignInExtra(
            debug: debug, baseUrl: url, testSignIn: test);
    const live = 'https://api.example.com';
    const local = 'http://localhost:8000';

    expect(extra(live), SignInExtra.none);
    expect(extra(live, test: true), SignInExtra.testAccount);
    expect(extra(live, debug: true), SignInExtra.testAccount);
    expect(extra(local, debug: true), SignInExtra.developer);
    expect(extra(local, debug: true, test: true), SignInExtra.testAccount);
  });
}
