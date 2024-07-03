import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:web_socket_channel/web_socket_channel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  final firstCamera = cameras.first;
  runApp(MyApp(camera: firstCamera));
}

class MyApp extends StatelessWidget {
  final CameraDescription camera;

  const MyApp({Key? key, required this.camera}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ControlPage(camera: camera),
    );
  }
}

class ControlPage extends StatefulWidget {
  final CameraDescription camera;

  const ControlPage({Key? key, required this.camera}) : super(key: key);

  @override
  _ControlPageState createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  Timer? _timer;
  bool _isCapturing = false;
  final _channel = WebSocketChannel.connect(Uri.parse('ws://127.0.0.1:8000/ws'));

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
    );
    _initializeControllerFuture = _controller.initialize();

    // Listen for WebSocket messages
    _channel.stream.listen((message) {
      _showAlert(context, message);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _channel.sink.close();
    super.dispose();
  }

  Future<void> sendFrame() async {
    if (_isCapturing) return; // Avoid overlapping captures

    setState(() {
      _isCapturing = true;
    });

    try {
      final XFile image = await _controller.takePicture();
      final Uint8List bytes = await image.readAsBytes();

      final uri = Uri.parse('http://127.0.0.1:8000/receive_frame');
      final request = http.MultipartRequest('POST', uri)
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: path.basename(image.path),
        ));

      final response = await request.send();

      if (response.statusCode == 200) {
        print('Frame sent successfully');
      } else {
        final responseBody = await response.stream.bytesToString();
        print('Failed to send frame: $responseBody');
      }
    } catch (e) {
      print('Error sending frame: $e');
    } finally {
      setState(() {
        _isCapturing = false;
      });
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
    final uri = Uri.parse('http://127.0.0.1:8000/start_motion_detection');
    final response = await http.post(uri);

    if (response.statusCode == 200) {
      print('Motion detection started');
    } else {
      print('Failed to start motion detection');
    }
  }

  Future<void> stopMotionDetection() async {
    final uri = Uri.parse('http://127.0.0.1:8000/stop_motion_detection');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      print('Motion detection stopped');
    } else {
      print('Failed to stop motion detection');
    }
  }

  void _showAlert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Alert'),
          content: Text(message),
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
                  height: 500,
                  width: 500,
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
                      child: const Text('Start Motion Detection'),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: () {
                        stopMotionDetection();
                        stopSendingFrames();
                      },
                      child: const Text('Stop Motion Detection'),
                    ),
                  ],
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
