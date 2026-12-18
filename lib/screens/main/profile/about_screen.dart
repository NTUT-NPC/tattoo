import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:tattoo/components/option_entry_tile.dart';
import 'package:tattoo/components/section_header.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/router/app_router.dart';
import 'package:tattoo/screens/main/profile/preference_providers.dart';
import 'package:tattoo/screens/main/profile/profile_providers.dart';
import 'package:tattoo/screens/whats_new_providers.dart';
import 'package:tattoo/services/github_service.dart';
import 'package:tattoo/services/update_service.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/launch_url.dart';

final packageInfoProvider = FutureProvider.autoDispose<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  const suffix = String.fromEnvironment('VERSION_SUFFIX');

  if (suffix.isEmpty) {
    return '${packageInfo.version} (${packageInfo.buildNumber})';
  }
  return '${packageInfo.version}-$suffix (${packageInfo.buildNumber})';
});

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  int _logoClickCount = 0;

  Future<void> _onLogoTap(BuildContext context, WidgetRef ref) async {
    _logoClickCount++;
    if (_logoClickCount != 7) return;

    _logoClickCount = 0;
    final prefs = ref.read(preferencesRepositoryProvider);
    final current = await prefs.get(PrefKey.showDangerZone);
    final newState = !current;
    await prefs.set(PrefKey.showDangerZone, newState);

    ref.invalidate(dangerZoneActionProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newState
                ? t.profile.dangerZone.barOpen
                : t.profile.dangerZone.barClosed,
          ),
          behavior: .fixed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contributorsAsync = ref.watch(contributorsProvider);
    final packageInfoAsync = ref.watch(packageInfoProvider);
    final showWeblateButton = ref.pref(PrefKey.showWeblateButton);
    final theme = Theme.of(context);

    final relatedLinks = [
      OptionEntryTile.icon(
        icon: Icons.new_releases_outlined,
        title: t.whatsNew.title.spaced,
        onTap: () async {
          final whatsNew = ref.read(whatsNewPromptProvider.notifier);
          final version = await getCurrentSemVer();
          await whatsNew.markSeen(version);
          if (context.mounted) context.push(AppRoutes.whatsNew);
        },
      ),
      OptionEntryTile.svg(
        svgIconAsset: 'assets/github_logo.svg',
        title: 'GitHub',
        description: t.about.viewSource,
        onTap: () => launchUrl(
          .parse('https://github.com/NTUT-NPC/tattoo'),
        ),
      ),
      OptionEntryTile.icon(
        icon: Icons.article_outlined,
        title: t.about.openSourceLicenses,
        description: t.about.viewOpenSourceLicenses.spaced,
        onTap: () => showLicensePage(
          context: context,
          applicationLegalese: t.about.copyright.spaced,
          applicationName: t.general.appTitle,
          applicationVersion: packageInfoAsync.value ?? '...',
        ),
      ),
      if (showWeblateButton)
        OptionEntryTile.icon(
          icon: Icons.translate,
          title: 'Weblate',
          description: t.about.helpTranslate.spaced,
          onTap: () => launchUrl(
            .parse('https://translate.ntut.app'),
          ),
        ),
      OptionEntryTile.icon(
        icon: Icons.privacy_tip,
        title: t.about.privacyPolicy,
        description: t.about.viewPrivacyPolicy,
        onTap: () => launchUrl(
          .parse(t.about.privacyPolicyUrl),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(t.profile.options.about.spaced),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const .all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  spacing: 16,
                  children: [
                    // App Logo and Version
                    Column(
                      spacing: 8,
                      children: [
                        GestureDetector(
                          onTap: () => _onLogoTap(context, ref),
                          child: SvgPicture.asset(
                            'assets/tat_icon.svg',
                            width: 80,
                            height: 80,
                            colorFilter: switch (theme.brightness) {
                              .dark => .mode(
                                theme.colorScheme.onSurfaceVariant,
                                .srcIn,
                              ),
                              .light => null,
                            },
                          ),
                        ),
                        Text(
                          t.general.appTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: .bold,
                          ),
                        ),
                        Text(
                          packageInfoAsync.value ?? '... (...)',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Description
                    Padding(
                      padding: const .symmetric(horizontal: 16),
                      child: Text(
                        t.about.description,
                        textAlign: .justify,
                      ),
                    ),

                    // Links Section
                    Column(
                      spacing: 8,
                      children: [
                        SectionHeader(title: t.about.relatedLinks),
                        ...relatedLinks,
                      ],
                    ),

                    // Contributors Section
                    contributorsAsync.when(
                      data: (contributors) => contributors == null
                          ? const SizedBox.shrink()
                          : Column(
                              spacing: 8,
                              children: [
                                SectionHeader(title: t.about.developers),
                                ...contributors.map(
                                  (contributor) => OptionEntryTile(
                                    leading: ClipRRect(
                                      borderRadius: .circular(12),
                                      child: Image.network(
                                        contributor.avatarUrl,
                                        width: 24,
                                        height: 24,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                                  width: 24,
                                                  height: 24,
                                                  color: theme.dividerColor,
                                                  child: const Icon(
                                                    Icons.person,
                                                    size: 16,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                      ),
                                    ),
                                    title: contributor.login,
                                    onTap: () => launchUrl(
                                      .parse(contributor.htmlUrl),
                                    ),
                                  ),
                                ),
                                OptionEntryTile.svg(
                                  svgIconAsset: 'assets/npc_logo.svg',
                                  title: t.profile.options.npcClub,
                                  actionIcon: .exitToApp,
                                  onTap: () =>
                                      launchUrl(.parse('https://ntut.club')),
                                ),
                              ],
                            ),
                      loading: () => Column(
                        spacing: 8,
                        children: [
                          SectionHeader(title: t.about.developers),
                          Skeletonizer(
                            child: Column(
                              spacing: 8,
                              children: .generate(
                                3,
                                (index) => const OptionEntryTile.icon(
                                  icon: Icons.person,
                                  title: 'Contributor Name',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      error: (err, stack) => Column(
                        spacing: 8,
                        children: [
                          SectionHeader(title: t.about.developers),
                          OptionEntryTile.svg(
                            svgIconAsset: 'assets/npc_logo.svg',
                            title: t.profile.options.npcClub,
                            onTap: () => launchUrl(.parse('https://ntut.club')),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Copyright
                    Text.rich(
                      TextSpan(text: t.about.copyright.spaced),
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: .center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
