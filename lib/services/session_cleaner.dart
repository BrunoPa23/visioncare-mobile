import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visioncare_app/presentation/information/viewmodel/information_view_model.dart';
import 'package:visioncare_app/presentation/information/viewmodel/instructions_view_model.dart';
import 'package:visioncare_app/presentation/information/viewmodel/side_effects_view_model.dart';
import 'package:visioncare_app/presentation/information/viewmodel/warnings_view_model.dart';
import 'package:visioncare_app/presentation/medicines/viewmodel/medicines_view_model.dart';
import 'package:visioncare_app/presentation/notifications/viewmodel/notifications_viewmodel.dart';
import 'package:visioncare_app/presentation/scanning/viewmodel/results_view_model.dart';
import 'package:visioncare_app/presentation/shared/viewmodel/medicine_provider.dart';
import 'package:visioncare_app/services/notification_service.dart';

final sessionCleanerProvider = Provider<SessionCleaner>((ref) => SessionCleaner(ref));

/// Borra lo que queda del usuario en el telefono cuando su sesion termina.
class SessionCleaner {
  final Ref _ref;

  SessionCleaner(this._ref);

  /// El usuario cerro sesion a proposito: el telefono puede pasar a otra persona,
  /// asi que tambien se cancelan sus recordatorios.
  Future<void> cancelReminders() => _ref.read(notificationServiceProvider).cancelAll();

  /// Quita de memoria las medicinas y las consultas del usuario.
  ///
  /// Es lo unico que se hace cuando la sesion vence sola: el paciente sigue siendo el mismo y
  /// debe seguir recibiendo los avisos de sus medicinas aunque no abra la app.
  void clearMemory() {
    _ref
      ..invalidate(getAllMedicinesProvider)
      ..invalidate(deletingMedicinesProvider)
      ..invalidate(medicineProvider)
      ..invalidate(notificationsViewModelProvider)
      ..invalidate(searchInformationProvider)
      ..invalidate(sideEffectsViewModelProvider)
      ..invalidate(warningsViewModelProvider)
      ..invalidate(instructionsViewModelProvider)
      ..invalidate(resultViewModelProvider);
  }
}
