import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visioncare_app/models/medicines.dart';
import 'package:visioncare_app/services/medication_service.dart';
import 'package:visioncare_app/services/notification_service.dart';

final getAllMedicinesProvider = FutureProvider<List<Medicines>>((ref) async {
  final medicinesService = ref.read(medicationServiceProvider);
  debugPrint("🔴 RECOGIENDO MEDICINAS");
  final response = await medicinesService.getAllMedicationById();
  return response;
});

//A Boton para eliminar en el view model
final deletingMedicinesProvider = StateProvider<Map<String, AsyncValue<void>>>((ref) => {});

Future<void> deleteMedicine(WidgetRef ref, String medicineId) async {
  final map = ref.read(deletingMedicinesProvider);
  // Marcar como cargando
  ref.read(deletingMedicinesProvider.notifier).state = {
    ...map,
    medicineId: const AsyncValue.loading(),
  };

  try {
    final medicinesService = ref.read(medicationServiceProvider);
    final deleted = await medicinesService.deleteMedication(medicineId);
    // Solo si el backend la borro: si fallo, la medicina sigue y sus avisos tambien
    if (deleted) await ref.read(notificationServiceProvider).cancelForMedicine(medicineId);
    // Borrar del estado de loading
    final newMap = Map<String, AsyncValue<void>>.from(ref.read(deletingMedicinesProvider));
    newMap.remove(medicineId);
    ref.read(deletingMedicinesProvider.notifier).state = newMap;

    // Refrescar lista
    ref.invalidate(getAllMedicinesProvider);
  } catch (e, st) {
    // Marcar error
    ref.read(deletingMedicinesProvider.notifier).state = {
      ...ref.read(deletingMedicinesProvider),
      medicineId: AsyncValue.error(e, st),
    };
  }
}
