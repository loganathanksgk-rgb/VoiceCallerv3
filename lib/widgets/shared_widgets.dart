// lib/widgets/shared_widgets.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

// ── Screen header with gradient ─────────────────────────────────
class VCHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  const VCHeader({super.key, required this.title, this.subtitle, this.actions});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.nunito(
                        fontSize: 26, fontWeight: FontWeight.w800,
                        color: Colors.white, letterSpacing: 0.2)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: GoogleFonts.nunito(fontSize: 13, color: Colors.white70)),
                ],
              ],
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

// ── Stat card ────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const StatCard({super.key, required this.label, required this.value,
      required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.nunito(
              fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.nunito(
              fontSize: 12, fontWeight: FontWeight.w500, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}

// ── Status badge ─────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String label) = switch (status.toUpperCase()) {
      'ANSWERED'  => (AppTheme.successBg, AppTheme.success, 'Answered'),
      'NO_ANSWER' => (AppTheme.errorBg,   AppTheme.error,   'No Answer'),
      'BUSY'      => (AppTheme.warningBg, AppTheme.warning,  'Busy'),
      'RUNNING'   => (AppTheme.infoBg,    AppTheme.primaryLight, 'Running'),
      'DONE'      => (AppTheme.successBg, AppTheme.success, 'Done'),
      'PENDING'   => (const Color(0xFFF4F4F4), AppTheme.textHint, 'Pending'),
      'CANCELLED' => (AppTheme.errorBg,   AppTheme.error,   'Cancelled'),
      _           => (AppTheme.primaryBg, AppTheme.primary, status),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onAction;

  const EmptyState({super.key, required this.icon, required this.title,
      required this.message, this.buttonLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(
                color: AppTheme.primaryBg,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.border, width: 1.5),
              ),
              child: Icon(icon, size: 40, color: AppTheme.primary.withOpacity(0.6)),
            ),
            const SizedBox(height: 20),
            Text(title, style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: GoogleFonts.nunito(
                fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
                textAlign: TextAlign.center),
            if (buttonLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: 18),
                label: Text(buttonLabel!),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Section label ────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        Text(text, style: GoogleFonts.nunito(
            fontSize: 13, fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary, letterSpacing: 0.8)),
        const Spacer(),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

// ── Contact avatar ───────────────────────────────────────────────
class ContactAvatar extends StatelessWidget {
  final String name;
  final Color color;
  final double size;
  const ContactAvatar({super.key, required this.name, required this.color, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(' ')
        .where((w) => w.isNotEmpty).take(2)
        .map((w) => w[0].toUpperCase()).join();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(initials.isEmpty ? '?' : initials,
            style: GoogleFonts.nunito(
                fontSize: size * 0.32, fontWeight: FontWeight.w700, color: color)),
      ),
    );
  }
}

// ── Progress bar ────────────────────────────────────────────────
class VCProgressBar extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final Color color;
  final double height;
  const VCProgressBar({super.key, required this.value, required this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: color.withOpacity(0.15),
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

// ── Info row ─────────────────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 16, color: AppTheme.textHint),
        const SizedBox(width: 10),
        Text(label, style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
        const Spacer(),
        Text(value, style: GoogleFonts.nunito(
            fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      ]),
    );
  }
}

// ── Confirm dialog ───────────────────────────────────────────────
Future<bool> showConfirmDialog(BuildContext context,
    {required String title, required String message, String confirmText = 'Delete',
     Color? confirmColor}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText,
              style: TextStyle(color: confirmColor ?? AppTheme.error, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return result ?? false;
}
