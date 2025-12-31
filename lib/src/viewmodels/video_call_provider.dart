import 'package:flutter/cupertino.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:video_call_app/src/core/services/video_call_service.dart';

class VideoCallProvider extends ChangeNotifier {
  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  late VideoCallService _videoCallService;

  Future<void> init() async {
    // _videoCallService = VideoCallService(
    //   localRenderer: localRenderer,
    //   remoteRenderer: remoteRenderer,
    // );

  }


  Future<void> startCall(String roomId)async{



  }

  Future<void> joinCall(String roomId)async{

  }

  Future<void> endCall(String romdId)async{

  }
}
