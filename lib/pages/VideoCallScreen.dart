import 'package:agora_uikit/agora_uikit.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// Video call through Agora. Everyone joins the same demo channel
/// (see AppConfig for the app id / channel / token).
class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final AgoraClient _client = AgoraClient(
    agoraConnectionData: AgoraConnectionData(
      appId: AppConfig.agoraAppId,
      channelName: AppConfig.agoraChannel,
      tempToken: AppConfig.agoraTempToken,
    ),
  );

  @override
  void initState() {
    super.initState();
    _client.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // leave with the red "end call" button, not the back key
      child: Scaffold(
        appBar: AppBar(title: const Text('videocall'), automaticallyImplyLeading: false),
        body: SafeArea(
          child: Stack(
            children: [
              AgoraVideoViewer(
                client: _client,
                layoutType: Layout.floating,
                showNumberOfUsers: true,
              ),
              AgoraVideoButtons(
                client: _client,
                enabledButtons: const [
                  BuiltInButtons.toggleMic,
                  BuiltInButtons.callEnd,
                  BuiltInButtons.toggleCamera,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
