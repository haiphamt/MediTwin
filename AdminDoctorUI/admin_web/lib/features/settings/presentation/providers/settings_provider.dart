import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_settings_repository.dart';

final settingsSubTabIndexProvider = StateProvider<int>((ref) => 0);

// --- TOPICS PROVIDER ---
class TopicsState {
  final bool isLoading;
  final String? error;
  final List<Topic> topics;

  TopicsState({this.isLoading = false, this.error, this.topics = const []});

  TopicsState copyWith({bool? isLoading, String? error, List<Topic>? topics}) {
    return TopicsState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      topics: topics ?? this.topics,
    );
  }
}

class TopicsNotifier extends StateNotifier<TopicsState> {
  final AdminSettingsRepository _repo;

  TopicsNotifier(this._repo) : super(TopicsState()) {
    loadTopics();
  }

  Future<void> loadTopics() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final topics = await _repo.getTopics();
      state = state.copyWith(isLoading: false, topics: topics);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addTopic(String name, String desc) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.addTopic(name, desc);
      await loadTopics();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateTopic(String id, String name, String desc) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.updateTopic(id, name, desc);
      await loadTopics();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteTopic(String id) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.deleteTopic(id);
      await loadTopics();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final topicsProvider = StateNotifierProvider<TopicsNotifier, TopicsState>((
  ref,
) {
  return TopicsNotifier(ref.watch(adminSettingsRepositoryProvider));
});

// --- PROFILE PROVIDER ---
class ProfileState {
  final bool isLoading;
  final String? error;
  final AdminProfile? profile;

  ProfileState({this.isLoading = false, this.error, this.profile});

  ProfileState copyWith({
    bool? isLoading,
    String? error,
    AdminProfile? profile,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // overwrite with null or value
      profile: profile ?? this.profile,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final AdminSettingsRepository _repo;

  ProfileNotifier(this._repo) : super(ProfileState()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final profile = await _repo.getAdminProfile();
      state = state.copyWith(isLoading: false, profile: profile);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> updateProfile(String name) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.updateAdminProfile(name);
      await loadProfile();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> changePassword(String oldPass, String newPass) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.changePassword(oldPass, newPass);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final adminProfileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
      return ProfileNotifier(ref.watch(adminSettingsRepositoryProvider));
    });

// --- NOTIFICATIONS PROVIDER ---
class NotificationsState {
  final bool isLoading;
  final String? error;
  final List<NotificationSetting> settings;

  NotificationsState({
    this.isLoading = false,
    this.error,
    this.settings = const [],
  });

  NotificationsState copyWith({
    bool? isLoading,
    String? error,
    List<NotificationSetting>? settings,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      settings: settings ?? this.settings,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final AdminSettingsRepository _repo;

  NotificationsNotifier(this._repo) : super(NotificationsState()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final settings = await _repo.getNotificationSettings();
      state = state.copyWith(isLoading: false, settings: settings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleSetting(String key, bool value) async {
    // Optimistic update
    final currentSettings = List<NotificationSetting>.from(state.settings);
    final index = currentSettings.indexWhere((s) => s.key == key);
    if (index != -1) {
      currentSettings[index] = currentSettings[index].copyWith(
        isEnabled: value,
      );
      state = state.copyWith(settings: currentSettings);

      try {
        await _repo.toggleNotification(key, value);
      } catch (e) {
        // Revert on failure
        await loadSettings();
      }
    }
  }
}

final notificationsSettingsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
      return NotificationsNotifier(ref.watch(adminSettingsRepositoryProvider));
    });
