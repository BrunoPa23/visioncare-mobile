import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visioncare_app/services/auth_service.dart';
import 'package:visioncare_app/services/session_cleaner.dart';

final homeViewmodelProvider = ChangeNotifierProvider<HomeViewmodel>((ref) {
  return HomeViewmodel(ref.read(authServiceProvider));
});

class HomeViewmodel extends ChangeNotifier {
  final AuthService _authService;

  HomeViewmodel(this._authService);

  Future<void> signOut(BuildContext context, WidgetRef ref) async {
    final result = await _authService.signOut();
    if (result) {
      final cleaner = ref.read(sessionCleanerProvider);
      await cleaner.cancelReminders();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/');
        cleaner.clearMemory();
      });
    }
    notifyListeners();
  }
}