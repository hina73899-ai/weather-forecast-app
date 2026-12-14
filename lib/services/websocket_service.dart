import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {

  late WebSocketChannel _channel;

  void connect() {

    _channel = WebSocketChannel.connect(
      Uri.parse('wss://your-server.com/socket'),
    );

    // print('WebSocket connected');
  }

  void sendMessage(String message) {

    _channel.sink.add(message);
  }

  void listenMessages() {

    _channel.stream.listen(
          (message) {

        // print('Message received: $message');

      },
      onError: (error) {

        // print('WebSocket error: $error');

      },
      onDone: () {

        // print('WebSocket disconnected');

      },
    );
  }

  void disconnect() {

    _channel.sink.close();
  }
}