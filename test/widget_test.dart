import 'package:flutter_test/flutter_test.dart';

import 'package:apptvbolivia/models/channel.dart';

void main() {
  test('Channel.fromJson lee un canal hls', () {
    final c = Channel.fromJson({
      'id': 'x',
      'name': 'Canal X',
      'type': 'hls',
      'url': 'https://example.com/a.m3u8',
      'color': '#112233',
    });
    expect(c.name, 'Canal X');
    expect(c.type, 'hls');
    expect(c.color.toARGB32(), 0xFF112233);
  });
}
