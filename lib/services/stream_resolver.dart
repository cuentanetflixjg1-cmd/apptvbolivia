import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/channel.dart';

class StreamException implements Exception {
  StreamException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Devuelve la URL HLS lista para reproducir. Para Dailymotion la URL lleva un
/// token que caduca, así que se debe resolver cada vez que se abre el canal.
Future<String> resolveStreamUrl(Channel c) async {
  switch (c.type) {
    case 'hls':
      final url = c.url;
      if (url == null || url.isEmpty) {
        throw StreamException('El canal no tiene URL configurada.');
      }
      return url;
    case 'dailymotion':
      return _resolveDailymotion(c.videoId);
    default:
      throw StreamException('Tipo de canal desconocido: ${c.type}');
  }
}

Future<String> _resolveDailymotion(String? videoId) async {
  if (videoId == null || videoId.isEmpty) {
    throw StreamException('El canal no tiene videoId.');
  }
  final r = await http
      .get(Uri.parse('https://www.dailymotion.com/player/metadata/video/$videoId'))
      .timeout(const Duration(seconds: 10));
  if (r.statusCode != 200) {
    throw StreamException('Dailymotion respondió ${r.statusCode}.');
  }
  final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  final err = j['error'];
  if (err is Map && err['message'] != null) {
    throw StreamException('${err['message']}');
  }
  final auto = (j['qualities'] as Map?)?['auto'] as List?;
  final url = (auto?.isNotEmpty ?? false) ? (auto!.first as Map)['url'] : null;
  if (url is! String) {
    throw StreamException('No se encontró el stream en la respuesta.');
  }
  return url;
}
