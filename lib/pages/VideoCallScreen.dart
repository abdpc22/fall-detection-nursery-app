import 'package:flutter/material.dart';
import 'package:agora_uikit/agora_uikit.dart';

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final AgoraClient _client = AgoraClient(
    // we used a static channel for demo purposes
    agoraConnectionData: AgoraConnectionData(
      appId: '2dea5278f9a3481987e85487bbd12199',
      channelName: 'video',
      tempToken:'007eJxTYDBh1QwsOfnk3PcMhTMltocka/piu+SDQjaLGd9sb3rx768Cg1FKaqKpkblFmmWisYmFoaWFeaqFqYmFeVJSiqGRoaUlm1d4WkMgI8POq7lMjAwQCOKzMpRlpqTmMzAAAE0oH0w=',
    ),
  );
  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  void _initAgora() async {
    await _client.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('videocall'),
          automaticallyImplyLeading: false,
        ),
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
            )),
      ),
    );
  }
}
