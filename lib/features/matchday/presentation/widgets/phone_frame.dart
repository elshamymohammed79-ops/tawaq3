import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.background),
              child: SizedBox.expand(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
