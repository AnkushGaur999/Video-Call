import 'package:flutter/material.dart';
import 'package:video_call_app/src/views/video_call_page.dart';

class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Room Screen")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text("Enter Room Id"),

              TextFormField(controller: _controller),

              ElevatedButton(
                onPressed: () {
                  if (_controller.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Please Enter RoomID")),
                    );

                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          VideoCallPage(callId: _controller.text, isCaller: true),
                    ),
                  );
                },
                child: Text("Join"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
