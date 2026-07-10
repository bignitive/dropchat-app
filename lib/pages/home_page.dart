import 'package:dropchat/components/bottom_fixed_banner_ad.dart';
import 'package:dropchat/components/native_ad_list_wrapper.dart';
import 'package:dropchat/config/flavor_config.dart';
import 'package:dropchat/constants/ad_unit_id.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../db.dart';
import '../models/message.dart';
import '../widgets/message_card.dart';
import '../widgets/message_modal.dart';
import '../widgets/share_number_modal.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../widgets/skeleton_card.dart';

/// Paints a dashed rounded rectangle border.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;
  final BorderRadius borderRadius;

  const _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 6,
    this.dashGap = 4,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

    final path =
        Path()..addRRect(
          borderRadius.toRRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        );

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final double end =
            (distance + dashWidth > metric.length)
                ? metric.length
                : distance + dashWidth;
        final segment = metric.extractPath(distance, end);
        canvas.drawPath(segment, paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      color != old.color ||
      strokeWidth != old.strokeWidth ||
      borderRadius != old.borderRadius;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Message> messages = [];
  String version = "";
  bool _loaded = false;

  // Double-back-to-exit
  DateTime? _lastBackPress;

  // Selection mode
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();

    _loadMessages();
    _loadVersion();
  }

  Future<void> _loadMessages() async {
    final db = await AppDatabase.instance();
    final data = await db.query('messages', orderBy: 'updated_at DESC');
    if (!mounted) return;
    setState(() {
      messages = data.map((e) => Message.fromMap(e)).toList();
      _loaded = true;
    });
  }

  Future<void> _deleteMessages(Iterable<Message> toDelete) async {
    final db = await AppDatabase.instance();
    for (final msg in toDelete) {
      await db.delete('messages', where: 'id = ?', whereArgs: [msg.id]);
    }
    _selectedIds.clear();
    _selectionMode = false;
    await _loadMessages();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text("${toDelete.length} chat(s) deleted")),
      );
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      version =
          "${info.appName} v${info.version}"
          "${AppConfig.isDev ? ' • dev' : ''}";
    });
  }

  void _toggleSelection(Message msg) {
    setState(() {
      if (_selectedIds.contains(msg.id)) {
        _selectedIds.remove(msg.id);
        if (_selectedIds.isEmpty) _selectionMode = false;
      } else {
        _selectedIds.add(msg.id!);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectedIds.clear();
      _selectionMode = false;
    });
  }

  Future<bool> _onWillPop() async {
    if (_selectionMode) {
      _exitSelectionMode();
      return false;
    }

    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text("Press back again to exit"),
              duration: Duration(seconds: 2),
            ),
          );
      }
      return false;
    }
    // Second press within 2s → actually exit
    await SystemNavigator.pop();
    return false;
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTap: () => openMessageModal(context, onSaved: _loadMessages),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: Colors.grey.shade300,
              strokeWidth: 1.5,
              dashWidth: 6,
              dashGap: 4,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              width: double.infinity,
              height: 192,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    "No chats yet — tap to create your first chat",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadMessages,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 4, bottom: 96),
        itemCount: messages.length + (messages.length ~/ 4),
        itemBuilder: (context, index) {
          if ((index + 1) % 5 == 0) {
            return NativeAdListWrapper(adUnitId: AdUnitId_Native);
          }

          final itemIndex = index - (index ~/ 5);
          final msg = messages[itemIndex];

          return MessageCard(
            message: msg,
            isSelectionMode: _selectionMode,
            isSelected: _selectedIds.contains(msg.id),
            onSelectChanged: (_) => _toggleSelection(msg),
            onEdit:
                _selectionMode
                    ? () {}
                    : () => openMessageModal(
                      context,
                      message: msg,
                      onSaved: _loadMessages,
                    ),
            onDelete: () => _deleteMessages([msg]),
            onShare: () => openShareNumberModal(context, msg),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // We handle back ourselves
        final shouldExit = await _onWillPop();
        if (shouldExit) {
          await SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title:
              _selectionMode
                  ? Text("${_selectedIds.length} selected")
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Chats"),
                      if (messages.isNotEmpty)
                        Text(
                          "${messages.length} saved",
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
          actions: [
            if (_selectionMode)
              TextButton(
                onPressed: _exitSelectionMode,
                child: const Text("Cancel"),
              )
            else if (messages.isNotEmpty)
              TextButton(
                onPressed: () => setState(() => _selectionMode = true),
                child: const Text("Select"),
              ),
          ],
          toolbarHeight: 68,
        ),
        body:
            !_loaded
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: buildSkeletonList(),
                  )
                : messages.isEmpty
                ? _buildEmptyState(context)
                : _buildList(context),
        floatingActionButton:
            messages.isEmpty || _selectionMode
                ? null
                : FloatingActionButton.extended(
                  onPressed:
                      () => openMessageModal(context, onSaved: _loadMessages),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text("New Chat"),
                ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Selection action bar
            if (_selectionMode && _selectedIds.isNotEmpty)
              Container(
                color: Theme.of(context).colorScheme.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: Theme.of(context).colorScheme.error,
                      onPressed: () async {
                        final toDelete =
                            messages
                                .where((m) => _selectedIds.contains(m.id))
                                .toList();

                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder:
                              (ctx) => AlertDialog(
                                title: const Text("Delete selected chats?"),
                                content: Text(
                                  "${toDelete.length} chat(s) will be permanently deleted.",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text("Cancel"),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          Theme.of(context).colorScheme.error,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                        );
                        if (confirmed == true) {
                          await _deleteMessages(toDelete);
                        }
                      },
                    ),
                    const Spacer(),
                    Text(
                      "${_selectedIds.length} selected",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  version.isEmpty ? "" : version,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),

            BottomFixedBannerAd(context),
          ],
        ),
      ),
    );
  }
}
