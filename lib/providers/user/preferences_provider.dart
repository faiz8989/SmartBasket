import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/supermarkets.dart';
import '../../services/persistence_service.dart';

class UserPreferences {
  final String shoppingMode;
  final Set<String> dietaryFilters;
  final Set<Supermarket> enabledStores;
  final bool notificationsEnabled;

  const UserPreferences({
    this.shoppingMode = 'budget',
    this.dietaryFilters = const {},
    this.enabledStores = const {
      Supermarket.tesco, Supermarket.asda, Supermarket.sainsburys,
      Supermarket.aldi, Supermarket.lidl, Supermarket.morrisons,
    },
    this.notificationsEnabled = true,
  });

  UserPreferences copyWith({
    String? shoppingMode,
    Set<String>? dietaryFilters,
    Set<Supermarket>? enabledStores,
    bool? notificationsEnabled,
  }) {
    return UserPreferences(
      shoppingMode: shoppingMode ?? this.shoppingMode,
      dietaryFilters: dietaryFilters ?? this.dietaryFilters,
      enabledStores: enabledStores ?? this.enabledStores,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class PreferencesNotifier extends StateNotifier<UserPreferences> {
  PreferencesNotifier() : super(_loadFromDisk());

  static UserPreferences _loadFromDisk() {
    try {
      final storeNames = PersistenceService.enabledStores;
      final stores = Supermarket.values
          .where((s) => storeNames.contains(s.name))
          .toSet();
      return UserPreferences(
        shoppingMode: PersistenceService.shoppingMode,
        dietaryFilters: PersistenceService.dietaryFilters.toSet(),
        enabledStores: stores.isNotEmpty ? stores : Supermarket.values.toSet(),
        notificationsEnabled: PersistenceService.notificationsEnabled,
      );
    } catch (_) {
      return const UserPreferences();
    }
  }

  void setShoppingMode(String mode) {
    state = state.copyWith(shoppingMode: mode);
    PersistenceService.setShoppingMode(mode);
  }

  void toggleDietaryFilter(String filter) {
    final updated = Set<String>.from(state.dietaryFilters);
    if (updated.contains(filter)) {
      updated.remove(filter);
    } else {
      updated.add(filter);
    }
    state = state.copyWith(dietaryFilters: updated);
    PersistenceService.setDietaryFilters(updated.toList());
  }

  void toggleStore(Supermarket store) {
    final updated = Set<Supermarket>.from(state.enabledStores);
    if (updated.contains(store) && updated.length > 1) {
      updated.remove(store);
    } else {
      updated.add(store);
    }
    state = state.copyWith(enabledStores: updated);
    PersistenceService.setEnabledStores(updated.map((s) => s.name).toList());
  }

  void setNotificationsEnabled(bool enabled) {
    state = state.copyWith(notificationsEnabled: enabled);
    PersistenceService.setNotificationsEnabled(enabled);
  }
}

final preferencesProvider =
    StateNotifierProvider<PreferencesNotifier, UserPreferences>((ref) {
  return PreferencesNotifier();
});
