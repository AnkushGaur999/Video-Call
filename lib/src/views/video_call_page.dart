import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:video_call_app/src/core/services/video_call_service.dart';

class VideoCallPage extends StatefulWidget {
  final String callId;
  final bool isCaller;

  const VideoCallPage({
    super.key,
    required this.callId,
    required this.isCaller,
  });

  @override
  State<VideoCallPage> createState() => _CallPageState();
}

class _CallPageState extends State<VideoCallPage> {
  final VideoCallService _service = VideoCallService();
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final granted = await PermissionService.requestCallPermissions();

    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Camera & Microphone permission required"),
          ),
        );
        Navigator.pop(context);
      }
      return;
    }

    _permissionGranted = true;
    await _service.initRenders();

    if (widget.isCaller) {
      await _service.createCall(widget.callId);
    } else {
      await _service.joinCall(widget.callId);
    }

    setState(() {});
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionGranted) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Video Call")),
      body: Column(
        children: [
          Expanded(
            child: RTCVideoView(
              _service.remoteRenderer,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
            ),
          ),
          Expanded(
            child: RTCVideoView(
              _service.localRenderer,
              mirror: true,
            ),
          ),
        ],
      ),
    );
  }
}



class PermissionService {
  static Future<bool> requestCallPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    final cameraGranted = statuses[Permission.camera]?.isGranted ?? false;
    final micGranted = statuses[Permission.microphone]?.isGranted ?? false;

    return cameraGranted && micGranted;
  }
}
