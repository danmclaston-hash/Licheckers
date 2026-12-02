// Start the game server.
//
// Settings come from environment variables (never put keys in the code):
//   PORT                   default 8080
//   SUPABASE_URL           e.g. https://abcd.supabase.co
//   SUPABASE_ANON_KEY      to check sign-in tokens
//   SUPABASE_SERVICE_KEY   to save games, ratings and tournament results
//   ALLOW_GUESTS           "false" to require an account (default: true)
// Without SUPABASE_URL it runs in development mode: everything in memory,
// and the sign-in token "id:Name" is trusted. Never run that in public.
import 'dart:io';

import 'package:licheckers_server/licheckers_server.dart';

Future<void> main() async {
  final env = Platform.environment;
  final url = env['SUPABASE_URL'];
  final Hub hub;
  if (url != null && url.isNotEmpty) {
    final anon = env['SUPABASE_ANON_KEY'], service = env['SUPABASE_SERVICE_KEY'];
    if (anon == null || service == null) {
      stderr.writeln('SUPABASE_ANON_KEY and SUPABASE_SERVICE_KEY are needed.');
      exit(1);
    }
    hub = Hub(
      auth: SupabaseAuthenticator(url, anon),
      store: SupabaseStore(url, service),
      allowGuests: env['ALLOW_GUESTS'] != 'false',
    );
  } else {
    stderr.writeln('DEVELOPMENT MODE: data in memory, tokens not checked.');
    hub = Hub(auth: DevAuthenticator(), store: MemoryStore());
  }
  hub.start();
  final port = int.tryParse(env['PORT'] ?? '') ?? 8080;
  final server = await serve(hub, port: port);
  print('Licheckers server on :${server.port}');
}
