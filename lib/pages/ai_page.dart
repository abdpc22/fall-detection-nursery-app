import '../utils/helpers.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:senior/config/app_config.dart';
import 'package:senior/style/AppColors.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class AiPage extends StatefulWidget {
  final CameraDescription camera;

  const AiPage({super.key, required this.camera});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  Timer? _timer;
  StreamSubscription<dynamic>? _subscription;
  bool _isCapturing = false;
  final _channel = WebSocketChannel.connect(Uri.parse(AppConfig.aiWebSocketUrl));

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
    );
    _initializeControllerFuture = _controller.initialize();

    // Listen for WebSocket messages
    _subscription = _channel.stream.listen((message) {
      if (mounted) _showAlert(context, message);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _subscription?.cancel();
    _controller.dispose();
    _channel.sink.close();
    super.dispose();
  }

  Future<void> sendFrame() async {
    if (_isCapturing) return; // Avoid overlapping captures

    _isCapturing = true;

    try {
      final XFile image = await _controller.takePicture();
      final Uint8List bytes = await image.readAsBytes();

      final uri = Uri.parse('${AppConfig.aiHttpBase}/receive_frame');
      final request = http.MultipartRequest('POST', uri)
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: image.name,
        ));

      final response = await request.send();

      if (response.statusCode == 200) {
        debugPrint('Frame sent successfully');
      } else {
        final responseBody = await response.stream.bytesToString();
        debugPrint('Failed to send frame: $responseBody');
      }
    } catch (e) {
      debugPrint('Error sending frame: $e');
    } finally {
      _isCapturing = false;
    }
  }

  void startSendingFrames() {
    _timer = Timer.periodic(const Duration(milliseconds: 34), (timer) {
      sendFrame();
    });
  }

  void stopSendingFrames() {
    _timer?.cancel();
  }

  Future<void> startMotionDetection() async {
    final uri = Uri.parse('${AppConfig.aiHttpBase}/start_motion_detection');
    final response = await http.post(uri);

    if (response.statusCode == 200) {
      debugPrint('Motion detection started');
    } else {
      debugPrint('Failed to start motion detection');
    }
  }

  Future<void> stopMotionDetection() async {
    final uri = Uri.parse('${AppConfig.aiHttpBase}/stop_motion_detection');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      debugPrint('Motion detection stopped');
    } else {
      debugPrint('Failed to stop motion detection');
    }
  }

  void _showAlert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(

          backgroundColor: AppColors.primary,
          title: const Text('Alert',style: TextStyle(color: Colors.black54 ),),
          content: Text(message,style: const TextStyle(color: Colors.black54,fontSize: 18),),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Motion Detection Control')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              children: [

                SizedBox(
                  width: 500,
                  height: 600,
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: CameraPreview(_controller),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        startMotionDetection();
                        startSendingFrames();
                      },
                      child: const Text('Start Detection'),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: () {
                        stopMotionDetection();
                        stopSendingFrames();
                      },
                      child: const Text('Stop Detection'),
                    ),
                  ],
                ),
              ],
            );
          } else {
            return const LoadingView();
          }
        },
      ),
    );
  }
}
