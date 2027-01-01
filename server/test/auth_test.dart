import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:licheckers_server/licheckers_server.dart';
import 'package:test/test.dart';

void main() {
  SupabaseAuthenticator auth({List<Object?> profiles = const [], int status = 200}) =>
      SupabaseAuthenticator('https://x.supabase.co', 'public-key', client: MockClient((r) async {
        expect(r.headers['apikey'], 'public-key');
        if (r.url.path == '/auth/v1/user') {
          expect(r.headers['Authorization'], 'Bearer token');
          return http.Response(
              jsonEncode({
                'id': 'u1',
                'email': 'amina.nakato@example.com',
                'user_metadata': {'name': 'Amina Nakato', 'username': 'Champion'},
              }),
              status);
        }
        expect(r.url.path, '/rest/v1/profiles');
        expect(r.url.queryParameters['id'], 'eq.u1');
        return http.Response(jsonEncode(profiles), 200);
      }));

  test('opponents see the profile name, never the sign-in name', () async {
    final id = await auth(profiles: [{'username': 'amina_ug'}]).verify('token');
    expect((id!.id, id.name, id.guest), ('u1', 'amina_ug', false));
  });

  test('without a profile the real name and email stay private', () async {
    expect((await auth().verify('token'))!.name, 'player');
  });

  test('a bad token is nobody', () async {
    expect(await auth(status: 401).verify('token'), isNull);
    // No answer is not a no: the player is not signed out for it.
    await expectLater(auth(status: 503).verify('token'), throwsStateError);
  });
}
