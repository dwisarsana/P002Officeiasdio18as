import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/core/storage/storage_service.dart';
import 'package:bathroom_ai/features/result/result_screen.dart';
import 'package:bathroom_ai/widgets/aqua_glass_container.dart';
import 'package:bathroom_ai/widgets/atmospheric_background.dart';
import 'dart:ui';
import 'dart:io';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _historyItems = [];
  bool _isLatestFirst = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    final history = StorageService().getHistory();
    history.sort((a, b) {
      final dateA = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return _isLatestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });

    setState(() {
      _historyItems = history;
    });
  }

  void _toggleSort() {
    setState(() {
      _isLatestFirst = !_isLatestFirst;
    });
    _loadHistory();
  }

  void _deleteItem(int index) {
    final item = _historyItems[index];
    if (item['id'] != null) {
      StorageService().deleteHistoryItem(item['id']);
    }
    setState(() {
      _historyItems.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          
          // Background Glow
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
              duration: 5.seconds,
              begin: const Offset(1, 1),
              end: const Offset(1.3, 1.3),
            ),
          ),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              _historyItems.isEmpty
                  ? SliverFillRemaining(child: _buildEmptyState())
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = _historyItems[index];
                            return _buildHistoryCard(index, item);
                          },
                          childCount: _historyItems.length,
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(
          child: _buildGlassIconButton(
            Icons.arrow_back_ios_new_rounded,
            () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _buildGlassIconButton(
            _isLatestFirst ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded,
            _toggleSort,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: const Text(
          "Design Archive",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassIconButton(IconData icon, VoidCallback onTap) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: IconButton(
            icon: Icon(icon, size: 18, color: Colors.white),
            onPressed: onTap,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(int index, Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Dismissible(
        key: Key(item['id'] ?? index.toString()),
        onDismissed: (direction) => _deleteItem(index),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 30),
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResultScreen(
                  isFromHistory: true,
                  prompt: item['prompt'] ?? '',
                  resultUrl: item['imageUrl'] ?? '',
                  originalImage: item['originalImagePath'] != null ? File(item['originalImagePath']) : null,
                ),
              ),
            );
          },
          child: AquaGlassContainer(
            height: 140,
            padding: EdgeInsets.zero,
            borderRadius: BorderRadius.circular(28),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(28)),
                    child: Hero(
                      tag: 'history-${item['id']}',
                      child: _buildThumbnail(item['imageUrl']),
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['bathroom_style'] ?? 'Bespoke Design',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['decor_type'] ?? 'Luxury Interior',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 10, color: Colors.white.withValues(alpha: 0.3)),
                            const SizedBox(width: 6),
                            Text(
                              item['timestamp']?.toString().split('T')[0] ?? 'Recent',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.3),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withValues(alpha: 0.15)),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms).moveX(begin: 30, end: 0);
  }

  Widget _buildThumbnail(String? url) {
    if (url == null) return Container(color: Colors.grey[900], child: const Icon(Icons.broken_image_outlined, color: Colors.white24));
    
    if (url.startsWith('data:image')) {
      return Image.memory(base64Decode(url.split(',').last), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    }
    if (url.startsWith('assets/')) {
      return Image.asset(url, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(color: Colors.grey[900], child: Center(child: CupertinoActivityIndicator(color: Colors.white24)));
      },
      errorBuilder: (_, __, ___) => Container(color: Colors.grey[900], child: const Icon(Icons.error_outline, color: Colors.white24)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.crystalAquaBlue.withValues(alpha: 0.1), width: 1.5),
              gradient: RadialGradient(
                colors: [AppColors.crystalAquaBlue.withValues(alpha: 0.1), Colors.transparent],
              ),
            ),
            child: Center(
              child: Icon(Icons.auto_awesome_mosaic_rounded, size: 64, color: AppColors.crystalAquaBlue.withValues(alpha: 0.3)),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: 3.seconds, curve: Curves.easeInOut),
          const SizedBox(height: 40),
          const Text(
            "Archive is Clear",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            "Your design history will appear here.",
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 15),
          ),
        ],
      ),
    );
  }
}
