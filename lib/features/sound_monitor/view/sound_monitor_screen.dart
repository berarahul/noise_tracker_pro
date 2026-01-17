import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../settings/provider/settings_provider.dart';
import '../provider/sound_monitor_provider.dart';
import '../widgets/decibel_gauge_widget.dart';
import '../widgets/sound_level_indicator.dart';

/// Main screen for sound monitoring
class SoundMonitorScreen extends StatefulWidget {
  const SoundMonitorScreen({super.key});

  @override
  State<SoundMonitorScreen> createState() => _SoundMonitorScreenState();
}

class _SoundMonitorScreenState extends State<SoundMonitorScreen> {
  @override
  void initState() {
    super.initState();
    // Sync settings when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSettings();
    });
  }

  void _syncSettings() {
    final settings = context.read<SettingsProvider>();
    context.read<SoundMonitorProvider>().updateSettings(
      threshold: settings.threshold,
      cancellationTime: settings.cancellationTime,
      alertEnabled: settings.alertEnabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SoundMonitorProvider, SettingsProvider>(
      builder: (context, monitor, settings, _) {
        // Auto-sync settings when they change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          monitor.updateSettings(
            threshold: settings.threshold,
            cancellationTime: settings.cancellationTime,
            alertEnabled: settings.alertEnabled,
          );
        });

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Header
                  _buildHeader(context, monitor),

                  const SizedBox(height: 32),

                  // Main gauge
                  Expanded(
                    flex: 3,
                    child: Center(
                      child: DecibelGaugeWidget(
                        currentDecibel: monitor.currentDecibel,
                        threshold: monitor.threshold,
                      ),
                    ),
                  ),

                  // Alert indicator
                  if (monitor.isAlertTriggered) _buildAlertBanner(context),

                  // Time until alert
                  if (monitor.isAboveThreshold && !monitor.isAlertTriggered)
                    _buildTimeUntilAlert(context, monitor),

                  const SizedBox(height: 16),

                  // Sound level waveform
                  Expanded(
                    flex: 1,
                    child: SoundLevelIndicator(
                      decibelHistory: monitor.decibelHistory,
                      threshold: monitor.threshold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Control buttons
                  _buildControlButton(context, monitor),

                  const SizedBox(height: 16),

                  // Status info
                  _buildStatusInfo(context, monitor),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, SoundMonitorProvider monitor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sound Monitor',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              monitor.isMonitoring ? 'Listening...' : 'Not monitoring',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: monitor.isMonitoring
                ? AppTheme.quietColor.withOpacity(0.15)
                : Colors.grey.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: monitor.isMonitoring
                      ? AppTheme.quietColor
                      : Colors.grey,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                monitor.isMonitoring ? 'Active' : 'Idle',
                style: TextStyle(
                  color: monitor.isMonitoring
                      ? AppTheme.quietColor
                      : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.dangerColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dangerColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber_rounded, color: AppTheme.dangerColor),
          const SizedBox(width: 8),
          Text(
            'NOISE ALERT - Threshold Exceeded!',
            style: TextStyle(
              color: AppTheme.dangerColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUntilAlert(
    BuildContext context,
    SoundMonitorProvider monitor,
  ) {
    final timeUntil = monitor.timeUntilAlert;
    if (timeUntil == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.moderateColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_outlined, color: AppTheme.moderateColor),
          const SizedBox(width: 8),
          Text(
            'Alert in ${timeUntil.toStringAsFixed(1)}s if noise persists',
            style: TextStyle(
              color: AppTheme.moderateColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(
    BuildContext context,
    SoundMonitorProvider monitor,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          if (monitor.isMonitoring) {
            monitor.stopMonitoring();
          } else {
            monitor.startMonitoring();
          }
        },
        icon: Icon(
          monitor.isMonitoring ? Icons.stop_rounded : Icons.mic_rounded,
          size: 24,
        ),
        label: Text(
          monitor.isMonitoring ? 'Stop Monitoring' : 'Start Monitoring',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: monitor.isMonitoring
              ? AppTheme.dangerColor
              : AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildStatusInfo(BuildContext context, SoundMonitorProvider monitor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem(
            context,
            'Threshold',
            Helpers.formatDecibelInt(monitor.threshold),
            Icons.tune_rounded,
          ),
          Container(
            width: 1,
            height: 40,
            color: isDark ? Colors.white12 : Colors.black12,
          ),
          _buildStatusItem(
            context,
            'Filter Time',
            Helpers.formatDuration(monitor.cancellationTime),
            Icons.timer_outlined,
          ),
          Container(
            width: 1,
            height: 40,
            color: isDark ? Colors.white12 : Colors.black12,
          ),
          _buildStatusItem(
            context,
            'Alert',
            monitor.alertEnabled ? 'On' : 'Off',
            Icons.notifications_active_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}
