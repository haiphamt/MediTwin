// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeRepository)
final homeRepositoryProvider = HomeRepositoryProvider._();

final class HomeRepositoryProvider
    extends $FunctionalProvider<HomeRepository, HomeRepository, HomeRepository>
    with $Provider<HomeRepository> {
  HomeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeRepositoryHash();

  @$internal
  @override
  $ProviderElement<HomeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeRepository create(Ref ref) {
    return homeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeRepository>(value),
    );
  }
}

String _$homeRepositoryHash() => r'745c400349e26546e4921f92e607ec5f1c20c6fd';

@ProviderFor(HomeReminders)
final homeRemindersProvider = HomeRemindersProvider._();

final class HomeRemindersProvider
    extends $AsyncNotifierProvider<HomeReminders, List<ReminderModel>> {
  HomeRemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeRemindersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeRemindersHash();

  @$internal
  @override
  HomeReminders create() => HomeReminders();
}

String _$homeRemindersHash() => r'd1fe42fe2fc62759712bc66fd8c71d9f536046d3';

abstract class _$HomeReminders extends $AsyncNotifier<List<ReminderModel>> {
  FutureOr<List<ReminderModel>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<ReminderModel>>, List<ReminderModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<ReminderModel>>, List<ReminderModel>>,
              AsyncValue<List<ReminderModel>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
