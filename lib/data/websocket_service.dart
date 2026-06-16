import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
<<<<<<< HEAD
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
=======
  // Variabel private agar aman
  WebSocketChannel? _channel;

  void connect() {
    // Gunakan 'localhost' jika di browser, '10.0.2.2' jika di Emulator
    _channel = WebSocketChannel.connect(Uri.parse('ws://10.0.2.2:8080'));
  }

  // Getter aman untuk stream
  Stream get stream => _channel!.stream.asBroadcastStream();

  // Getter aman untuk sink (mengirim pesan)
  // Ini yang dicari oleh fruit_screen.dart
  WebSocketChannel? get channel => _channel;

  void dispose() => _channel?.sink.close();
>>>>>>> e0cfaf59fa6bbfcf7c9c621d6c000aadb2c38015
}
