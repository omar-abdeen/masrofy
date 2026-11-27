import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/income/data/income_entry_model.dart';
import 'package:masrofy/features/income/repository/income_repository.dart';

final incomeControllerProvider =
    AsyncNotifierProvider<IncomeController, List<IncomeEntryModel>>(
      IncomeController.new,
    );

class IncomeController extends AsyncNotifier<List<IncomeEntryModel>> {
  @override
  Future<List<IncomeEntryModel>> build() async {
    final uid = ref.watch(authUserIdProvider);
    if (uid == null) return [];
    return _getEntries();
  }

  Future<List<IncomeEntryModel>> _getEntries() {
    return ref.read(incomeRepositoryProvider).getIncomeEntries();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_getEntries);
  }

  Future<void> addEntry(IncomeEntryModel entry) async {
    await _runMutation(
      () => ref.read(incomeRepositoryProvider).addIncomeEntry(entry),
    );
  }

  Future<void> updateEntry(IncomeEntryModel entry) async {
    await _runMutation(
      () => ref.read(incomeRepositoryProvider).updateIncomeEntry(entry),
    );
  }

  Future<void> deleteEntry(String id) async {
    await _runMutation(
      () => ref.read(incomeRepositoryProvider).deleteIncomeEntry(id),
    );
  }

  Future<void> _runMutation(Future<void> Function() mutation) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await mutation();
      return _getEntries();
    });
    state = result;
    if (result.hasError) {
      Error.throwWithStackTrace(result.error!, result.stackTrace!);
    }
  }
}
