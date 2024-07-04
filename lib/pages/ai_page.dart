import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:senior/style/AppColors.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class AiPage extends StatefulWidget {
  final CameraDescription camera;

  const AiPage({Key? key, required this.camera}) : super(key: key);

  @override
  _AiPageState createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  Timer? _timer;
  bool _isCapturing = false;
  final _channel = WebSocketChannel.connect(Uri.parse('ws://10.0.2.2:8000/ws'));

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

      final uri = Uri.parse('http://10.0.2.2:8000/receive_frame');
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
    final uri = Uri.parse('http://10.0.2.2:8000/start_motion_detection');
    final response = await http.post(uri);

    if (response.statusCode == 200) {
      print('Motion detection started');
    } else {
      print('Failed to start motion detection');
    }
  }

  Future<void> stopMotionDetection() async {
    final uri = Uri.parse('http://10.0.2.2:8000/stop_motion_detection');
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
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
