import 'package:dropchat/components/bottom_fixed_banner_ad.dart';
import 'package:flutter/material.dart';
import '../db.dart';
import '../models/message.dart';
import '../widgets/message_card.dart';
import '../widgets/message_modal.dart';
import '../widgets/share_number_modal.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../admob/consent_manager.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Message> messages = [];
  String version = "";

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _loadVersion();
  }

  Future<void> _loadMessages() async {
    final db = await AppDatabase.instance();
    final data = await db.query('messages', orderBy: 'updated_at DESC');
    setState(() {
      messages = data.map((e) => Message.fromMap(e)).toList();
    });
  }

  Future<void> _deleteMessage(int id) async {
    final db = await AppDatabase.instance();
    await db.delete('messages', where: 'id = ?', whereArgs: [id]);
    _loadMessages();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      version = "${info.appName} v${info.version}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chats")),
      body:
          messages.isEmpty
              ? const Center(child: Text("No chats yet"))
              : ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return MessageCard(
                    message: msg,
                    onEdit:
                        () => openMessageModal(
                          context,
                          message: msg,
                          onSaved: _loadMessages,
                        ),
                    onDelete: () => _deleteMessage(msg.id!),
                    onShare: () => openShareNumberModal(context, msg),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openMessageModal(context, onSaved: _loadMessages),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Version text stays inside SafeArea
          SafeArea(
            top: false, // Only protect bottom padding for the text
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                version.isEmpty ? "Loading..." : version,
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Banner outside SafeArea
          BottomFixedBannerAd(
            context,
          ), // your component that handles placeholder + banner
        ],
      ),
    );
  }
}
