import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../provider/settings_provider.dart';

/// Settings screen for configuring app preferences
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<SettingsProvider>(
          builder: (context, settings, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Customize your noise monitoring preferences',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Threshold Section
                  _buildSectionTitle(
                    context,
                    'Noise Threshold',
                    Icons.tune_rounded,
                  ),
                  const SizedBox(height: 16),
                  _buildThresholdCard(context, settings),

                  const SizedBox(height: 24),

                  // Cancellation Time Section
                  _buildSectionTitle(
                    context,
                    'Filter Duration',
                    Icons.timer_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildCancellationTimeCard(context, settings),

                  const SizedBox(height: 24),

                  // Toggles Section
                  _buildSectionTitle(
                    context,
                    'Preferences',
                    Icons.settings_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildTogglesCard(context, settings),

                  const SizedBox(height: 24),

                  // Info Section
                  _buildInfoCard(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildThresholdCard(BuildContext context, SettingsProvider settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Alert when noise exceeds',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.getDecibelColor(
                      settings.threshold,
                    ).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    Helpers.formatDecibelInt(settings.threshold),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getDecibelColor(settings.threshold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.getDecibelColor(settings.threshold),
                thumbColor: AppTheme.getDecibelColor(settings.threshold),
                overlayColor: AppTheme.getDecibelColor(
                  settings.threshold,
                ).withOpacity(0.2),
              ),
              child: Slider(
                value: settings.threshold,
                min: AppConstants.minThreshold,
                max: AppConstants.maxThreshold,
                divisions: 70,
                onChanged: (value) => settings.setThreshold(value),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AppConstants.minThreshold.toInt()} dB',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                Text(
                  Helpers.getSoundLevelDescription(settings.threshold),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.getDecibelColor(settings.threshold),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${AppConstants.maxThreshold.toInt()} dB',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancellationTimeCard(
    BuildContext context,
    SettingsProvider settings,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Ignore noise shorter than',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    Helpers.formatDuration(settings.cancellationTime),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Sudden sounds like coughs, door slams, or falling objects will be filtered out',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            Slider(
              value: settings.cancellationTime,
              min: AppConstants.minCancellationTime,
              max: AppConstants.maxCancellationTime,
              divisions: 19,
              onChanged: (value) => settings.setCancellationTime(value),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Helpers.formatDuration(AppConstants.minCancellationTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                Text(
                  Helpers.formatDuration(AppConstants.maxCancellationTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTogglesCard(BuildContext context, SettingsProvider settings) {
    return Card(
      child: Column(
        children: [
          _buildSwitchTile(
            context,
            icon: Icons.notifications_active_outlined,
            title: 'Alert Sound',
            subtitle: 'Play beep when threshold is exceeded',
            value: settings.alertEnabled,
            onChanged: (value) => settings.setAlertEnabled(value),
          ),
          Divider(
            height: 1,
            indent: 56,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
          ),
          _buildSwitchTile(
            context,
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Use dark theme',
            value: settings.darkMode,
            onChanged: (value) => settings.setDarkMode(value),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'How It Works',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoItem(
              context,
              '1.',
              'The app monitors ambient sound using your microphone',
            ),
            _buildInfoItem(
              context,
              '2.',
              'When sound exceeds your threshold, a timer starts',
            ),
            _buildInfoItem(
              context,
              '3.',
              'If noise persists beyond the filter duration, an alert triggers',
            ),
            _buildInfoItem(
              context,
              '4.',
              'Brief sounds (like coughs) are automatically ignored',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
