// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_health_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Computes [ProjectHealth] for a single project by combining
/// existing Riverpod providers (no new DB queries).
///
/// Watches project detail, next action, and project tasks to derive
/// health status, stalled days, and progress.

@ProviderFor(projectHealth)
final projectHealthProvider = ProjectHealthFamily._();

/// Computes [ProjectHealth] for a single project by combining
/// existing Riverpod providers (no new DB queries).
///
/// Watches project detail, next action, and project tasks to derive
/// health status, stalled days, and progress.

final class ProjectHealthProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProjectHealth>,
          ProjectHealth,
          Stream<ProjectHealth>
        >
    with $FutureModifier<ProjectHealth>, $StreamProvider<ProjectHealth> {
  /// Computes [ProjectHealth] for a single project by combining
  /// existing Riverpod providers (no new DB queries).
  ///
  /// Watches project detail, next action, and project tasks to derive
  /// health status, stalled days, and progress.
  ProjectHealthProvider._({
    required ProjectHealthFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectHealthProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectHealthHash();

  @override
  String toString() {
    return r'projectHealthProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProjectHealth> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProjectHealth> create(Ref ref) {
    final argument = this.argument as String;
    return projectHealth(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectHealthProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectHealthHash() => r'5c6b53d42df146a17394a9e0ed2d45b378a3f965';

/// Computes [ProjectHealth] for a single project by combining
/// existing Riverpod providers (no new DB queries).
///
/// Watches project detail, next action, and project tasks to derive
/// health status, stalled days, and progress.

final class ProjectHealthFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProjectHealth>, String> {
  ProjectHealthFamily._()
    : super(
        retry: null,
        name: r'projectHealthProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Computes [ProjectHealth] for a single project by combining
  /// existing Riverpod providers (no new DB queries).
  ///
  /// Watches project detail, next action, and project tasks to derive
  /// health status, stalled days, and progress.

  ProjectHealthProvider call(String projectId) =>
      ProjectHealthProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectHealthProvider';
}

/// Computes health for all projects, sorted by severity
/// (needs_action first, then stalled, then healthy).
///
/// Watches [projectListProvider] and computes health for each project.

@ProviderFor(allProjectsHealth)
final allProjectsHealthProvider = AllProjectsHealthProvider._();

/// Computes health for all projects, sorted by severity
/// (needs_action first, then stalled, then healthy).
///
/// Watches [projectListProvider] and computes health for each project.

final class AllProjectsHealthProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProjectHealth>>,
          List<ProjectHealth>,
          FutureOr<List<ProjectHealth>>
        >
    with
        $FutureModifier<List<ProjectHealth>>,
        $FutureProvider<List<ProjectHealth>> {
  /// Computes health for all projects, sorted by severity
  /// (needs_action first, then stalled, then healthy).
  ///
  /// Watches [projectListProvider] and computes health for each project.
  AllProjectsHealthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allProjectsHealthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allProjectsHealthHash();

  @$internal
  @override
  $FutureProviderElement<List<ProjectHealth>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ProjectHealth>> create(Ref ref) {
    return allProjectsHealth(ref);
  }
}

String _$allProjectsHealthHash() => r'3e98d49318c4a8fe63b082f107ee62b842015bc4';
