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

String _$projectMutationsHash() => r'0ab500e1a3bac42055940ac30cfa736f627f821d';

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

/// Provides a reactive stream of a single project by [projectId].

@ProviderFor(projectDetail)
final projectDetailProvider = ProjectDetailFamily._();

/// Provides a reactive stream of a single project by [projectId].

final class ProjectDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProjectModel?>,
          ProjectModel?,
          Stream<ProjectModel?>
        >
    with $FutureModifier<ProjectModel?>, $StreamProvider<ProjectModel?> {
  /// Provides a reactive stream of a single project by [projectId].
  ProjectDetailProvider._({
    required ProjectDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectDetailHash();

  @override
  String toString() {
    return r'projectDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProjectModel?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProjectModel?> create(Ref ref) {
    final argument = this.argument as String;
    return projectDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectDetailHash() => r'd82c64ae3fbafc8cf5b3ee0dec6c78b49f097cca';

/// Provides a reactive stream of a single project by [projectId].

final class ProjectDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProjectModel?>, String> {
  ProjectDetailFamily._()
    : super(
        retry: null,
        name: r'projectDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of a single project by [projectId].

  ProjectDetailProvider call(String projectId) =>
      ProjectDetailProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectDetailProvider';
}

/// Provides a reactive stream of project progress (total/completed counts).

@ProviderFor(projectProgress)
final projectProgressProvider = ProjectProgressFamily._();

/// Provides a reactive stream of project progress (total/completed counts).

final class ProjectProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProjectProgress>,
          ProjectProgress,
          Stream<ProjectProgress>
        >
    with $FutureModifier<ProjectProgress>, $StreamProvider<ProjectProgress> {
  /// Provides a reactive stream of project progress (total/completed counts).
  ProjectProgressProvider._({
    required ProjectProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectProgressHash();

  @override
  String toString() {
    return r'projectProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProjectProgress> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProjectProgress> create(Ref ref) {
    final argument = this.argument as String;
    return projectProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectProgressHash() => r'ef33e7abe1e15cf14561ce370207dde4cb249d08';

/// Provides a reactive stream of project progress (total/completed counts).

final class ProjectProgressFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProjectProgress>, String> {
  ProjectProgressFamily._()
    : super(
        retry: null,
        name: r'projectProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of project progress (total/completed counts).

  ProjectProgressProvider call(String projectId) =>
      ProjectProgressProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectProgressProvider';
}

/// Provides a reactive stream of the Next Action task for a project.

@ProviderFor(projectNextAction)
final projectNextActionProvider = ProjectNextActionFamily._();

/// Provides a reactive stream of the Next Action task for a project.

final class ProjectNextActionProvider
    extends
        $FunctionalProvider<
          AsyncValue<TaskModel?>,
          TaskModel?,
          Stream<TaskModel?>
        >
    with $FutureModifier<TaskModel?>, $StreamProvider<TaskModel?> {
  /// Provides a reactive stream of the Next Action task for a project.
  ProjectNextActionProvider._({
    required ProjectNextActionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectNextActionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectNextActionHash();

  @override
  String toString() {
    return r'projectNextActionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<TaskModel?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<TaskModel?> create(Ref ref) {
    final argument = this.argument as String;
    return projectNextAction(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectNextActionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectNextActionHash() => r'b3548a487efa016f7163a3efe94940de5e407527';

/// Provides a reactive stream of the Next Action task for a project.

final class ProjectNextActionFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TaskModel?>, String> {
  ProjectNextActionFamily._()
    : super(
        retry: null,
        name: r'projectNextActionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of the Next Action task for a project.

  ProjectNextActionProvider call(String projectId) =>
      ProjectNextActionProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectNextActionProvider';
}

/// Provides a reactive stream of tasks belonging to a project.

@ProviderFor(projectTasks)
final projectTasksProvider = ProjectTasksFamily._();

/// Provides a reactive stream of tasks belonging to a project.

final class ProjectTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of tasks belonging to a project.
  ProjectTasksProvider._({
    required ProjectTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectTasksHash();

  @override
  String toString() {
    return r'projectTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return projectTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectTasksHash() => r'0624b83395af506c56d48913dd10862f6a12c64a';

/// Provides a reactive stream of tasks belonging to a project.

final class ProjectTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  ProjectTasksFamily._()
    : super(
        retry: null,
        name: r'projectTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of tasks belonging to a project.

  ProjectTasksProvider call(String projectId) =>
      ProjectTasksProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectTasksProvider';
}
