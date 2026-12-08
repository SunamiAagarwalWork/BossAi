import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';
import '../widgets/glow_button.dart';

/// Section 7: Glass-style Contact form + Jaipur location + Footer.
class ContactSection extends StatefulWidget {
  const ContactSection({
    super.key,
    required this.scrollEngine,
    required this.minHeight,
    required this.onBackToTop,
  });

  final ScrollEngine scrollEngine;
  final double minHeight;
  final VoidCallback onBackToTop;

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.backgroundElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borderActive),
        ),
        content: Text(
          'Thank you, ${_nameCtrl.text.trim()}. Your inquiry has been recorded locally for BossAi (${AppContent.contactEmail}).',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = Responsive.of(context);
    final isMobile = device == DeviceClass.mobile;
    final theme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: widget.minHeight),
      padding: EdgeInsets.only(
        left: isMobile ? 20 : (device == DeviceClass.tablet ? 40 : 72),
        right: isMobile ? 20 : (device == DeviceClass.tablet ? 40 : 72),
        top: isMobile ? 64 : 96,
        bottom: 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: AnimatedBuilder(
            animation: widget.scrollEngine,
            builder: (context, child) {
              final p = widget.scrollEngine.progressFor(SectionId.contact);
              final fadeT = MathUtils.remap(p, 0.0, 0.55);
              return Opacity(
                opacity: fadeT,
                child: Transform.translate(
                  offset: Offset(0, (1 - fadeT) * 20),
                  child: child,
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoColumn(theme, isMobile),
                      const SizedBox(height: 28),
                      _buildFormCard(theme, isMobile),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: _buildInfoColumn(theme, isMobile)),
                      const SizedBox(width: 56),
                      Expanded(flex: 6, child: _buildFormCard(theme, isMobile)),
                    ],
                  ),
                const SizedBox(height: 72),
                _buildFooter(theme, isMobile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(TextTheme theme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppContent.contactEyebrow,
          style: theme.labelMedium?.copyWith(color: AppColors.accent),
        ),
        const SizedBox(height: 14),
        Text(
          AppContent.contactHeading,
          style: theme.displayMedium?.copyWith(fontSize: isMobile ? 32 : 44),
        ),
        const SizedBox(height: 16),
        Text(AppContent.contactSubheading, style: theme.bodyLarge),
        const SizedBox(height: 28),
        GlassCard(
          reduceBlur: isMobile,
          padding: const EdgeInsets.all(20),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow(
                Icons.location_on_outlined,
                'Studio Location',
                '${AppContent.location} (IST / UTC+5:30)',
              ),
              const SizedBox(height: 14),
              _detailRow(
                Icons.person_outline_rounded,
                'Leadership',
                '${AppContent.founderName} — ${AppContent.founderTitle}',
              ),
              const SizedBox(height: 14),
              _detailRow(
                Icons.mail_outline_rounded,
                'Direct Contact',
                AppContent.contactEmail,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.pureWhite),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard(TextTheme theme, bool isMobile) {
    return GlassCard(
      reduceBlur: isMobile,
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      borderRadius: 22,
      child: _submitted
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Text('Message ready to send', style: theme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Thanks for reaching out to BossAi. This static Flutter web demo validates and stores your message locally—connect your backend endpoint or mailto integration to dispatch emails.',
                  style: theme.bodyMedium,
                ),
                const SizedBox(height: 20),
                GlowButton(
                  label: 'Send another message',
                  primary: false,
                  onPressed: () {
                    _formKey.currentState?.reset();
                    _nameCtrl.clear();
                    _companyCtrl.clear();
                    _emailCtrl.clear();
                    _messageCtrl.clear();
                    setState(() => _submitted = false);
                  },
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Dr. Ananya Sharma',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _companyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Company / Organization',
                      hintText: 'BioPharma Labs Pvt. Ltd.',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your organization'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Work Email',
                      hintText: 'name@company.com',
                    ),
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (trimmed.isEmpty || !trimmed.contains('@')) {
                        return 'Please enter a valid work email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'How can BossAi help?',
                      hintText:
                          'Tell us about your clinical, assay, or regulatory data workflows...',
                    ),
                    validator: (v) => (v == null || v.trim().length < 8)
                        ? 'Please share a brief note (at least 8 characters)'
                        : null,
                  ),
                  const SizedBox(height: 22),
                  GlowButton(
                    label: 'Send inquiry',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _handleSubmit,
                    primary: true,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildFooter(TextTheme theme, bool isMobile) {
    return Column(
      children: [
        const Divider(color: AppColors.borderSubtle),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.pureWhite,
                    boxShadow: [
                      BoxShadow(color: Color(0xAAFFFFFF), blurRadius: 8),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    '${AppContent.brandName} · ${AppContent.location} · Led by ${AppContent.founderName}',
                    style: theme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: widget.onBackToTop,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Back to top',
                      style: theme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.north_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
