// What a refused sign-in says to the person.

import 'package:flutter_test/flutter_test.dart';
import 'package:jackdaw/data/auth/auth_api.dart';

import '../helpers/stub_dio.dart';

void main() {
  const words =
      'Your IP address is in France. Sign-in from this country is blocked.';

  AuthApi api(int status, String body) =>
      AuthApi(stubDio(StubAdapter((_) => (status: status, body: body))));

  Matcher says(String message) => throwsA(
        isA<AuthException>().having((e) => e.message, 'message', message),
      );

  Future<void> login(AuthApi a) =>
      a.mobileLogin(email: 'o@example.com', password: 'pw', deviceName: 'd');
  Future<void> pair(AuthApi a) => a.claimPairing(code: 'c', deviceName: 'd');

  for (final (name, signIn) in [('password', login), ('pair code', pair)]) {
    test('$name: a blocked country is said in the server words', () async {
      await expectLater(
        signIn(api(403, '{"error":"$words","code":"policy_signin_country"}')),
        says(words),
      );
    });
  }

  test('another refusal keeps its own words', () async {
    await expectLater(
      login(api(401, '{"error":"no"}')),
      says('Invalid email or password.'),
    );
    await expectLater(
      pair(api(403, '{"error":"no"}')),
      throwsA(isA<AuthException>().having(
        (e) => e.message,
        'message',
        startsWith("That code didn't work"),
      )),
    );
  });
}
