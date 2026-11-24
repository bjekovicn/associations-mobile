import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';

/// Full-screen loading overlay shown while associations and categories are loaded.
/// User cannot dismiss or exit. Styled to match app theme.
class DataLoadingScreen extends StatelessWidget {
  const DataLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(Assets.images.background.path),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Icon(
                    Icons.hourglass_top_rounded,
                    size: 72,
                    color: context.colors.primary.withValues(alpha: 0.9),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    context.l10n.loadingDataTitle,
                    style: context.textTheme.headlineMedium!.copyWith(
                      color: context.colors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.loadingDataMessage,
                    style: context.textTheme.bodyLarge!.copyWith(
                      color: context.colors.primary.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.colors.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 20,
                          color: context.colors.primary.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.loadingDataDuration,
                            style: context.textTheme.labelLarge!.copyWith(
                              color: context.colors.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
