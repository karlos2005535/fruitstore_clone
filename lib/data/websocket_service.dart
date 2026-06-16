import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  WebSocketChannel? _channel;

  factory WebSocketService() => _instance;
  WebSocketService._internal();

  void connect() {
    // Cek apakah sudah terhubung, jika belum baru konek
    if (_channel == null) {
      _channel = WebSocketChannel.connect(Uri.parse('ws://10.0.2.2:8080'));
    }
  }

  WebSocketChannel? get channel => _channel;
  Stream get stream => _channel!.stream.asBroadcastStream();

  void dispose() {
    // Jangan langsung di-close di setiap widget,
    // hanya close saat aplikasi benar-benar ditutup
  }
}
