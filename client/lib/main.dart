import 'dart:developer';
import 'dart:io';

import 'package:app/group_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Socket App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Socket Clinet'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late IO.Socket socket;
  final messageCtrl = TextEditingController();
  final roomCtrl = TextEditingController();
  final otherRoomCtrl = TextEditingController();
  final roomNameCtrl = TextEditingController();
  List<Map<String, dynamic>> message = [];

  void initSocketConnection() {
    String socketUrl;
    String token =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFzZGZkc2tmanMiLCJpYXQiOjE3NTQ0MDUyNDV9.oJhP2vnaLaWOJKZX72DqFOpLeaqWEqr-ZitHeAxFzwA";

    if (kIsWeb) {
      // For Flutter Web
      socketUrl = 'http://localhost:3001'; // or your web server address
    } else if (Platform.isAndroid) {
      // For Android emulator
      socketUrl = 'http://10.0.2.2:3001';
    } else {
      // For iOS, desktop, or other platforms (adjust if needed)
      socketUrl = 'http://localhost:3001';
    }

    socket = IO.io(
      socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({"token": token})
          .build(),
    );


    socket.on('error', (data) {
      log('🔴 Socket error: $data');
    });

    socket.onError((data) {
      log('Socket Error ${data}');
    });

    socket.onConnect((data) {
      log('Connected to $socketUrl $data');
    });

    socket.onDisconnect((data) {
      log('Disconnected');
    });

    socket.on("welcome", (data) {
      log("welcome : $data");
      roomCtrl.text = data['socketId'];
      setState(() {});
    });

    socket.on('recive-message', (data) {
      log('message recive - $data');
      message.insert(0, data);
      setState(() {});
    });

    // Add other listeners as needed
  }

  @override
  void initState() {
    log("Connecting...");
    initSocketConnection();
    super.initState();
  }

  @override
  void dispose() {
    socket.destroy();
    super.dispose();
  }

  /// send message event
  void sendMessage(String msg) {
    socket.emit("message", [
      {'msg': msg, 'roomId': roomCtrl.text, 'otherRoomId': otherRoomCtrl.text},
    ]);
  }

  /// join group event
  void joinGroup(String group) {
    socket.emit("join-group", group);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GroupScreen(group: group, socket: socket),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            color: Colors.amber.withValues(alpha: 0.2),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Join Room',
                      fillColor: Colors.white,
                      filled: true,
                    ),
                    controller: roomNameCtrl,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    joinGroup(roomNameCtrl.text);
                    roomNameCtrl.text = '';
                    setState(() {});
                  },
                  child: Text('Join'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              spacing: 10,
              children: [
                CupertinoTextField(
                  placeholder: 'My Socket Id',
                  controller: roomCtrl,
                ),
                CupertinoTextField(
                  placeholder: 'Room Id',
                  controller: otherRoomCtrl,
                ),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Type message..',
                          fillColor: Colors.white,
                          filled: true,
                        ),
                        controller: messageCtrl,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        sendMessage(messageCtrl.text);
                        messageCtrl.text = '';
                        setState(() {});
                      },
                      child: Text('Send'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: message.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(message[index]['msg']),
                  minTileHeight: 30,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
