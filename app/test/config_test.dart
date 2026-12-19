import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/online/config.dart';

void main() {
  test('a full game server address is used as it is', () {
    expect(OnlineConfig.serverUri('wss://play.example.com/ws', Uri.parse('https://a.dev/')).toString(),
        'wss://play.example.com/ws');
  });

  test('a path is taken from the page address, https becomes wss', () {
    expect(OnlineConfig.serverUri('/ws', Uri.parse('https://licheckers.x.workers.dev/play?c=1')).toString(),
        'wss://licheckers.x.workers.dev/ws');
    expect(OnlineConfig.serverUri('/ws', Uri.parse('http://localhost:8799/')).toString(),
        'ws://localhost:8799/ws');
  });
}
