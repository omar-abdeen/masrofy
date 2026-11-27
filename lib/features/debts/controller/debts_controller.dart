import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/debts/models/debts_model.dart';
import 'package:masrofy/features/debts/repository/debts_repository.dart';

final debtsControllerProvider =
    AsyncNotifierProvider<DebtsController, List<DebtModel>>(
      DebtsController.new,
    );

class DebtsController extends AsyncNotifier<List<DebtModel>> {
  @override
  Future<List<DebtModel>> build() async {
    final uid = ref.watch(authUserIdProvider);
    if (uid == null) return [];
    return _getDebts();
  }

  DebtsRepository get _debtsRepository => ref.read(debtsRepositoryProvider);

  Future<List<DebtModel>> _getDebts() {
    return _debtsRepository.getDebts();
  }

  Future<void> refreshDebts() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_getDebts);
  }

  Future<void> addDebt(DebtModel debt) async {
    await _runMutation(() => _debtsRepository.addDebt(debt));
  }

  Future<void> deleteDebt(String id) async {
    await _runMutation(() => _debtsRepository.deleteDebt(id));
  }

  Future<void> updateDebt(DebtModel debt) async {
    await _runMutation(() => _debtsRepository.updateDebt(debt));
  }

  Future<void> _runMutation(Future<void> Function() mutation) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await mutation();
      return _getDebts();
    });
    state = result;
    if (result.hasError) {
      Error.throwWithStackTrace(result.error!, result.stackTrace!);
    }
  }
}
