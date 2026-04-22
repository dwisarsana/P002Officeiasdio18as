import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/widgets/aqua_glass_container.dart';
import 'package:bathroom_ai/widgets/atmospheric_background.dart';
import 'package:bathroom_ai/src/constant.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _devMode = false;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final dev = await isDeveloperModeEnabled();
    if (mounted) setState(() => _devMode = dev);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.backgroundLight,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          
          // Background Glow
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
              duration: 4.seconds,
              begin: const Offset(1, 1),
              end: const Offset(1.2, 1.2),
            ),
          ),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildUserInfoCard(),
                    const SizedBox(height: 32),
                    _buildSectionTitle("General Preferences"),
                    const SizedBox(height: 12),
                    _buildSettingsItem(
                      icon: Icons.restore_rounded,
                      title: "Restore Purchases",
                      subtitle: "Sync items from your App Store",
                      color: const Color(0xFF6366F1),
                      onTap: () async {
                        final ok = await restorePurchases();
                        if (mounted) {
                          _showFeedback(ok ? "Restored successfully!" : "No purchases found.");
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildSettingsItem(
                      icon: Icons.delete_sweep_outlined,
                      title: "Clear All Data",
                      subtitle: "Reset all history and settings",
                      color: Colors.redAccent,
                      onTap: () => _confirmClearData(),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle("About & Legal"),
                    const SizedBox(height: 12),
                    _buildSettingsItem(
                      icon: Icons.privacy_tip_outlined,
                      title: "Privacy Policy",
                      subtitle: "Read our data protection terms",
                      color: const Color(0xFF10B981),
                      onTap: () => launchUrl(Uri.parse(kPrivacyPolicyUrl)),
                    ),
                    const SizedBox(height: 16),
                    _buildSettingsItem(
                      icon: Icons.description_outlined,
                      title: "Terms of Use",
                      subtitle: "User agreement and guidelines",
                      color: const Color(0xFFF59E0B),
                      onTap: () => launchUrl(Uri.parse(kTermsOfUseUrl)),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: 32),
                      _buildDebugSection(),
                    ],
                    const SizedBox(height: 60),
                    _buildFooter(),
                    const SizedBox(height: 40),
                  ]),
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
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(
          child: ClipRRect(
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
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textMain),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).scale(),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: const Text(
          "Studio Settings",
          style: TextStyle(
            color: AppColors.textMain,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        background: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildUserInfoCard() {
    return ValueListenableBuilder<bool>(
      valueListenable: premiumListenable,
      builder: (context, isPro, _) {
        return ValueListenableBuilder<int>(
          valueListenable: tokenBalanceListenable,
          builder: (context, tokens, _) {
            final accentColor = isPro ? AppColors.sunlightGold : AppColors.crystalAquaBlue;
            return AquaGlassContainer(
              padding: const EdgeInsets.all(24),
              borderRadius: BorderRadius.circular(32),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: accentColor.withValues(alpha: 0.15),
                          child: Icon(
                            isPro ? Icons.auto_awesome : Icons.person_rounded,
                            color: accentColor,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isPro ? "Premium Designer" : "Free Explorer",
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: AppColors.textMain,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isPro ? "Unlimited access enabled" : "Standard creative tier",
                              style: TextStyle(
                                color: AppColors.textMain.withValues(alpha: 0.5),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          "Balance",
                          tokens.toString(),
                          Icons.generating_tokens_rounded,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FutureBuilder<int>(
                          future: getTotalGenerationCount(),
                          builder: (context, snap) {
                            return _buildMetricTile(
                              "Created",
                              (snap.data ?? 0).toString(),
                              Icons.brush_rounded,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  if (!isPro) ...[
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => manageOrUpgrade(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFF59E0B).withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              "GET UNLIMITED ACCESS",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    ).animate().fadeIn(delay: 200.ms).moveY(begin: 20, end: 0);
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.textMain,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMain.withValues(alpha: 0.4),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AquaGlassContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(24),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textMain,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white.withValues(alpha: 0.2)),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).moveX(begin: 10, end: 0);
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.4),
        fontSize: 11,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildDebugSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Lab Settings"),
        const SizedBox(height: 12),
        AquaGlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Developer Overrides",
                    style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  Switch.adaptive(
                    value: _devMode,
                    activeTrackColor: AppColors.crystalAquaBlue,
                    onChanged: (v) async {
                      await setDeveloperMode(v);
                      setState(() => _devMode = v);
                    },
                  ),
                ],
              ),
              if (_devMode) ...[
                const Divider(height: 24, color: Colors.white10),
                _debugAction("Add 10 Credits", () => debugAddTokens(10)),
                _debugAction("Unlock All Assets", () => debugSetPremium(true)),
                _debugAction("Reset Limits", () => debugResetDailyUsage()),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _debugAction(String label, VoidCallback action) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 8),
      onPressed: action,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)),
          const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white30),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset('assets/icon.png', width: 16, height: 16, errorBuilder: (_, __, ___) => const Icon(Icons.auto_awesome, size: 14, color: Colors.white30)),
                ),
                const SizedBox(width: 8),
                Text(
                  "Bathroom AI Studio v1.2.5",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.2),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Crafted for visionaries by AI Engineers",
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.15),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }

  void _showFeedback(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.grey[900],
        content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _confirmClearData() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text("Destroy Laboratory Data?"),
        content: const Text(
          "This will incinerate your history and creative credits. This operation is permanent.",
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text("Keep Designs"),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text("Destroy All"),
            onPressed: () async {
              await clearAllData();
              if (mounted) {
                Navigator.pop(context);
                _showFeedback("Storage purified.");
              }
            },
          ),
        ],
      ),
    );
  }
}
