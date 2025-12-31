import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class VideoCallService {
  RTCPeerConnection? peerConnection;
  MediaStream? localStream;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _remoteDescriptionSet = false;

  final Map<String, dynamic> configuration = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };


  Future<void> initRenders() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
  }


  Future<void> createPeerConnections(
      String roomId,
      bool isCaller,
      ) async {
    peerConnection = await createPeerConnection(configuration);

    localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': true,
    });

    localRenderer.srcObject = localStream;

    for (var track in localStream!.getTracks()) {
      peerConnection!.addTrack(track, localStream!);
    }

    peerConnection!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        remoteRenderer.srcObject = event.streams.first;
      }
    };


    peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null) return;

      final collection = isCaller
          ? 'callerCandidates'
          : 'calleeCandidates';

      _firestore
          .collection('calls')
          .doc(roomId)
          .collection(collection)
          .add(candidate.toMap());
    };


    final remoteCollection = isCaller
        ? 'calleeCandidates'
        : 'callerCandidates';

    _firestore
        .collection('calls')
        .doc(roomId)
        .collection(remoteCollection)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null) {
            peerConnection!.addCandidate(
              RTCIceCandidate(
                data['candidate'],
                data['sdpMid'],
                data['sdpMLineIndex'],
              ),
            );
          }
        }
      }
    });
  }


  Future<void> createCall(String roomId) async {
    await createPeerConnections(roomId, true);

    final offer = await peerConnection!.createOffer();
    await peerConnection!.setLocalDescription(offer);

    await _firestore.collection('calls').doc(roomId).set({
      'offer': offer.toMap(),
    });


    _firestore.collection('calls').doc(roomId).snapshots().listen(
          (snapshot) async {
        if (!_remoteDescriptionSet &&
            snapshot.data()?['answer'] != null) {
          final answer = snapshot['answer'];

          await peerConnection!.setRemoteDescription(
            RTCSessionDescription(answer['sdp'], answer['type']),
          );

          _remoteDescriptionSet = true;
        }
      },
    );
  }


  Future<void> joinCall(String roomId) async {
    await createPeerConnections(roomId, false);

    final callDoc = await _firestore.collection('calls').doc(roomId).get();
    final offer = callDoc['offer'];

    await peerConnection!.setRemoteDescription(
      RTCSessionDescription(offer['sdp'], offer['type']),
    );

    final answer = await peerConnection!.createAnswer();
    await peerConnection!.setLocalDescription(answer);

    await _firestore.collection('calls').doc(roomId).update({
      'answer': answer.toMap(),
    });
  }


  Future<void> dispose() async {
    await localRenderer.dispose();
    await remoteRenderer.dispose();
    await peerConnection?.close();
    await localStream?.dispose();
  }
}
