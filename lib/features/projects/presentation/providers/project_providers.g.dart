// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of all projects with task counts.
///
/// Watches the project repository stream and automatically updates
/// the UI when projects change in the database.

@ProviderFor(projectList)
final projectListProvider = ProjectListProvider._();

/// Provides a reactive stream of all projects with task counts.
///
/// Watches the project repository stream and automatically updates
/// the UI when projects change in the database.

final class ProjectListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProjectModel>>,
          List<ProjectModel>,
          Stream<List<ProjectModel>>
        >
    with
        $FutureModifier<List<ProjectModel>>,
        $StreamProvider<List<ProjectModel>> {
  /// Provides a reactive stream of all projects with task counts.
  ///
  /// Watches the project repository stream and automatically updates
  /// the UI when projects change in the database.
  ProjectListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectListHash();

  @$internal
  @override
  $StreamProviderElement<List<ProjectModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProjectModel>> create(Ref ref) {
    return projectList(ref);
  }
}

String _$projectListHash() => r'6759fbd9fabe620503929044627cd200f055d1ec';

/// Notifier for project mutations (create, update, delete).
///
/// Named [ProjectMutations] to avoid Riverpod codegen name collision
/// with the [projectList] stream provider.

@ProviderFor(ProjectMutations)
final projectMutationsProvider = ProjectMutationsProvider._();

/// Notifier for project mutations (create, update, delete).
///
/// Named [ProjectMutations] to avoid Riverpod codegen name collision
/// with the [projectList] stream provider.
final class ProjectMutationsProvider
    extends $AsyncNotifierProvider<ProjectMutations, void> {
  /// Notifier for project mutations (create, update, delete).
  ///
  /// Named [ProjectMutations] to avoid Riverpod codegen name collision
  /// with the [projectList] stream provider.
  ProjectMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectMutationsHash();

  @$internal
  @override
  ProjectMutations create() => ProjectMutations();
}

String _$projectMutationsHash() => r'293f4c80c41629bb7408652f50460de58941b83a';

/// Notifier for project mutations (create, update, delete).
///
/// Named [ProjectMutations] to avoid Riverpod codegen name collision
/// with the [projectList] stream provider.

abstract class _$ProjectMutations extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
