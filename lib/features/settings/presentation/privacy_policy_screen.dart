import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';

/// Halaman lengkap Kebijakan Privasi Nurani (P-04 & M8 Siap rilis).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final sections = [
      (
        icon: Icons.verified_user_outlined,
        title: l10n.privacySectionNoTrackingTitle,
        body: l10n.privacySectionNoTrackingBody,
      ),
      (
        icon: Icons.location_on_outlined,
        title: l10n.privacySectionLocationTitle,
        body: l10n.privacySectionLocationBody,
      ),
      (
        icon: Icons.storage_outlined,
        title: l10n.privacySectionLocalDataTitle,
        body: l10n.privacySectionLocalDataBody,
      ),
      (
        icon: Icons.security_outlined,
        title: l10n.privacySectionPermissionsTitle,
        body: l10n.privacySectionPermissionsBody,
      ),
      (
        icon: Icons.public_outlined,
        title: l10n.privacySectionPublicUrlTitle,
        body: l10n.privacySectionPublicUrlBody,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicyPageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.privacy_tip_outlined,
                      size: 32,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.privacyPolicySubtitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < sections.length; i++) ...[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            sections[i].icon,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            sections[i].title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sections[i].body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < sections.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
