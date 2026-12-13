import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../theme/app_toast_theme.dart';

enum AppToastType { success, error, warning, info }

class AppToastService {
  AppToastService._();

  static final AppToastService instance = AppToastService._();
  final Map<String, ToastificationItem> _active = {};

  void showSuccess({
    required String message,
    String title = 'Success',
    BuildContext? context,
    Duration? duration,
  }) {
    _show(
      context: context,
      type: AppToastType.success,
      title: title,
      message: message,
      duration: duration ?? const Duration(seconds: 4),
    );
  }

  void showError({
    required String message,
    String title = 'Error',
    BuildContext? context,
    Duration? duration,
  }) {
    _show(
      context: context,
      type: AppToastType.error,
      title: title,
      message: message,
      duration: duration ?? const Duration(seconds: 6),
    );
  }

  void showWarning({
    required String message,
    String title = 'Warning',
    BuildContext? context,
    Duration? duration,
  }) {
    _show(
      context: context,
      type: AppToastType.warning,
      title: title,
      message: message,
      duration: duration ?? const Duration(seconds: 5),
    );
  }

  void showInfo({
    required String message,
    String title = 'Information',
    BuildContext? context,
    Duration? duration,
  }) {
    _show(
      context: context,
      type: AppToastType.info,
      title: title,
      message: message,
      duration: duration ?? const Duration(seconds: 4),
    );
  }

  void dismissAll({bool delayForAnimation = true}) {
    _active.clear();
    Toastification().dismissAll(delayForAnimation: delayForAnimation);
  }

  void _show({
    required BuildContext? context,
    required AppToastType type,
    required String title,
    required String message,
    required Duration duration,
  }) {
    final key = '${type.name}|$title|$message';
    final existing = _active[key];
    if (existing != null &&
        Toastification().findToastificationItem(existing.id) != null) {
      return;
    }

    final item = Toastification().showCustom(
      context: context,
      alignment: Alignment.topCenter,
      animationDuration: const Duration(milliseconds: 360),
      autoCloseDuration: duration,
      animationBuilder: _tawaq3Animation,
      callbacks: ToastificationCallbacks(
        onDismissed: (_) => _active.remove(key),
        onAutoCompleteCompleted: (_) => _active.remove(key),
      ),
      builder: (toastContext, toastItem) {
        return _AppToast(
          key: Key('app-toast-${type.name}'),
          item: toastItem,
          type: type,
          title: title,
          message: message,
          onDismiss: () {
            _active.remove(key);
            Toastification().dismiss(toastItem);
          },
        );
      },
    );

    _active[key] = item;
  }

  Widget _tawaq3Animation(
    BuildContext context,
    Animation<double> animation,
    Alignment alignment,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, -0.28),
      end: Offset.zero,
    ).animate(curved);
    final scale = Tween<double>(begin: 0.96, end: 1).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: slide,
        child: ScaleTransition(
          scale: scale,
          alignment: Alignment.topCenter,
          child: child,
        ),
      ),
    );
  }
}

class _AppToast extends StatelessWidget {
  const _AppToast({
    super.key,
    required this.item,
    required this.type,
    required this.title,
    required this.message,
    required this.onDismiss,
  });

  final ToastificationItem item;
  final AppToastType type;
  final String title;
  final String message;
  final VoidCallback onDismiss;

  Color get accent {
    switch (type) {
      case AppToastType.success:
        return AppToastTheme.success;
      case AppToastType.error:
        return AppToastTheme.error;
      case AppToastType.warning:
        return AppToastTheme.warning;
      case AppToastType.info:
        return AppToastTheme.info;
    }
  }

  IconData get icon {
    switch (type) {
      case AppToastType.success:
        return Icons.check_rounded;
      case AppToastType.error:
        return Icons.error_outline_rounded;
      case AppToastType.warning:
        return Icons.warning_amber_rounded;
      case AppToastType.info:
        return Icons.sports_soccer_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => item.pause(),
      onExit: (_) => item.start(),
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0).abs() > 160) onDismiss();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppToastTheme.maxWidth),
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppToastTheme.surface,
                borderRadius: BorderRadius.circular(AppToastTheme.radius),
                border: Border.all(
                  color: accent.withValues(alpha: 0.38),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x5C000000),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppToastTheme.radius),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Icon(icon, color: accent, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(title, style: AppToastTheme.titleStyle),
                                const SizedBox(height: 3),
                                Text(
                                  message,
                                  style: AppToastTheme.messageStyle,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: onDismiss,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppToastTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 0,
                      child: item.hasTimer
                          ? ToastTimerAnimationBuilder(
                              item: item,
                              builder: (context, progress, _) {
                                return SizedBox(
                                  height: 2,
                                  child: LinearProgressIndicator(
                                    value: 1 - progress,
                                    backgroundColor: Colors.transparent,
                                    valueColor: AlwaysStoppedAnimation(accent),
                                  ),
                                );
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
