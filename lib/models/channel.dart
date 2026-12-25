import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

/// Si lo defines, el catálogo se descarga de esta URL (JSON con el mismo
/// formato que assets/channels.json) y el archivo local queda de respaldo.
/// Ejemplo: 'https://tu-usuario.github.io/apptvbolivia/channels.json'
const String kRemoteCatalogUrl = '';

class Channel {
  const Channel({
    required this.id,
    required this.name,
    required this.type,
    this.url,
    this.videoId,
    this.color = const Color(0xFF37474F),
  });

  final String id;
  final String name;

  /// 'hls' (URL directa .m3u8) o 'dailymotion' (se resuelve con videoId).
  final String type;
  final String? url;
  final String? videoId;
  final Color color;

  factory Channel.fromJson(Map<String, dynamic> j) {
    return Channel(
      id: j['id'] as String,
      name: j['name'] as String,
      type: j['type'] as String,
      url: j['url'] as String?,
      videoId: j['videoId'] as String?,
      color: _parseColor(j['color'] as String?),
    );
  }

  static Color _parseColor(String? hex) {
    if (hex == null) return const Color(0xFF37474F);
    final h = hex.replaceFirst('#', '');
    return Color(int.parse(h.length == 6 ? 'FF$h' : h, radix: 16));
  }
}

List<Channel> _parse(String body) => (jsonDecode(body) as List)
    .map((e) => Channel.fromJson(e as Map<String, dynamic>))
    .toList();

/// Carga el catálogo: remoto si está configurado y responde, si no el local.
Future<List<Channel>> loadChannels() async {
  if (kRemoteCatalogUrl.isNotEmpty) {
    try {
      final r = await http
          .get(Uri.parse(kRemoteCatalogUrl))
          .timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) return _parse(utf8.decode(r.bodyBytes));
    } catch (_) {
      // Sin red o JSON inválido: se usa el catálogo incluido en la app.
    }
  }
  return _parse(await rootBundle.loadString('assets/channels.json'));
}
