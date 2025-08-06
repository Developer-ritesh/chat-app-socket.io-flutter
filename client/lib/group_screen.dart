import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:socket_io_client/src/socket.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key, required this.group, required this.socket});
  final String group;
  final Socket socket;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  List<Map<String, dynamic>> message = [];
  final messageCtrl = TextEditingController();

  @override
  void initState() {
    widget.socket.on('message', (data) {
      log('message - $data');
    });
    widget.socket.on('recive-message', (data) {
      log('message recive - $data');
      message.insert(0, data);
      setState(() {});
    });
    super.initState();
  }

  /// send message event
  void sendMessage(String msg) {
    widget.socket.emit("message", [
      {'msg': msg, 'room': widget.group},
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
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
