import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../routes/app_routes.dart';
import '../services/database_service.dart';
import '../services/photo_service.dart';
import '../widgets/custom_cards.dart';
import '../widgets/reusable_buttons.dart';

/// Shows the logo while storage opens, then moves on to Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late Future<void> _photos;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _photos = PhotoService.instance.init();
    _start();
  }

  Future<void> _start() async {
    try {
      await Future.wait([
        DatabaseService.instance.init(),
        _photos,
        Future<void>.delayed(AppConstants.splashDuration),
      ]);
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (error) {
      debugPrint('Could not open storage: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() {
      _failed = false;
      _photos = PhotoService.instance.init();
    });
    _start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 2 * AppSizes.pagePadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Image.asset(AppConstants.logo, width: 48, height: 48),
                      const SizedBox(width: 12),
                      Text(AppConstants.appName, style: AppText.display),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    child: AspectRatio(
                      aspectRatio: 350 / 286,
                      child:
                          Image.asset(AppConstants.dogImage, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const StatusBadge(
                    label: 'CARE TOGETHER. WORRY LESS.',
                    color: AppColors.lightBlue,
                  ),
                  const SizedBox(height: 14),
                  Text('Their whole world.\nYour helping paws.',
                      style: AppText.display),
                  const SizedBox(height: 24),
                  if (_failed) ...[
                    Text('PawPal could not open its storage.',
                        style: AppText.body),
                    const SizedBox(height: 12),
                    AppButton(label: 'Try again', onPressed: _retry),
                  ] else
                    const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.orange, strokeWidth: 3),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
