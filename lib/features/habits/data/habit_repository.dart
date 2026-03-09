import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/habit_completion_dao.dart';
import 'package:task_gtd/core/database/daos/habit_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:uuid/uuid.dart';

part 'habit_repository.g.dart';

/// Provides the [HabitRepository] singleton via Riverpod.
@riverpod
HabitRepository habitRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return HabitRepository(
    db.habitDao,
    db.habitCompletionDao,
    hlcService,
    onMutation: syncHook,
  );
}

/// Repository bridging habit domain models and the Drift DAOs.
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class HabitRepository {
  HabitRepository(
    this._habitDao,
    this._completionDao,
    this._hlcService, {
    this.onMutation,
  });

  final HabitDao _habitDao;
  final HabitCompletionDao _completionDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

  static const _uuid = Uuid();

  // ─── Habit queries ───

  /// Watches all non-archived habits, mapped to [HabitModel].
  Stream<List<HabitModel>> watchAllHabits() {
    return _habitDao.watchAllHabits().map(
          (rows) => rows.map(_toHabitModel).toList(),
        );
  }

  /// Watches a single habit by [id].
  Stream<HabitModel?> watchHabitById(String id) {
    return _habitDao.watchHabitById(id).map(
          (row) => row == null ? null : _toHabitModel(row),
        );
  }

  // ─── Habit mutations ───

  /// Creates a new habit with the given fields.
  ///
  /// Generates a UUIDv7 ID and stamps CRDT metadata.
  Future<String> createHabit({
    required String title,
    String emoji = '',
    String frequency = 'daily',
    int weeklyTarget = 1,
    int graceDays = 1,
    int maxSkipsPerWeek = 1,
    String timeOfDay = 'anytime',
    String? linkedTaskId,
  }) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _habitDao.insertHabit(
      HabitsCompanion.insert(
        id: id,
        title: title,
        emoji: Value(emoji),
        frequency: Value(frequency),
        weeklyTarget: Value(weeklyTarget),
        graceDays: Value(graceDays),
        maxSkipsPerWeek: Value(maxSkipsPerWeek),
        timeOfDay: Value(timeOfDay),
        linkedTaskId: linkedTaskId != null
            ? Value(linkedTaskId)
            : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates a habit's fields.
  Future<void> updateHabit(
    String id, {
    String? title,
    String? emoji,
    String? frequency,
    int? weeklyTarget,
    int? graceDays,
    int? maxSkipsPerWeek,
    String? timeOfDay,
    String? linkedTaskId,
    int? sortOrder,
  }) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _habitDao.updateHabit(
      id,
      HabitsCompanion(
        title: title != null ? Value(title) : const Value.absent(),
        emoji: emoji != null ? Value(emoji) : const Value.absent(),
        frequency: frequency != null ? Value(frequency) : const Value.absent(),
        weeklyTarget:
            weeklyTarget != null ? Value(weeklyTarget) : const Value.absent(),
        graceDays: graceDays != null ? Value(graceDays) : const Value.absent(),
        maxSkipsPerWeek: maxSkipsPerWeek != null
            ? Value(maxSkipsPerWeek)
            : const Value.absent(),
        timeOfDay: timeOfDay != null ? Value(timeOfDay) : const Value.absent(),
        linkedTaskId:
            linkedTaskId != null ? Value(linkedTaskId) : const Value.absent(),
        sortOrder: sortOrder != null ? Value(sortOrder) : const Value.absent(),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Archives a habit (preserves history, hidden from active list).
  Future<void> archiveHabit(String id) async {
    await _habitDao.archiveHabit(id,
        archived: true, hlcService: _hlcService);
    onMutation?.call();
  }

  /// Restores an archived habit.
  Future<void> restoreHabit(String id) async {
    await _habitDao.archiveHabit(id,
        archived: false, hlcService: _hlcService);
    onMutation?.call();
  }

  /// Soft-deletes a habit via CRDT tombstone.
  Future<void> deleteHabit(String id) async {
    await _habitDao.deleteHabit(id, _hlcService);
    onMutation?.call();
  }

  /// Finds the habit linked to [taskId], or null if none.
  Future<HabitModel?> findHabitByLinkedTaskId(String taskId) async {
    final row = await _habitDao.findHabitByLinkedTaskId(taskId);
    return row == null ? null : _toHabitModel(row);
  }

  // ─── Completion mutations ───

  /// Records a completion for a habit on a specific date.
  ///
  /// Normalizes the date to midnight and prevents duplicate completions.
  Future<void> completeForDate({
    required String habitId,
    required DateTime date,
    String? note,
  }) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);

    // Check for existing completion on this date
    final existing =
        await _completionDao.getCompletionForHabitOnDate(habitId, normalizedDate);
    if (existing != null) return; // Already completed for this date

    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _completionDao.insertCompletion(
      HabitCompletionsCompanion.insert(
        id: id,
        habitId: habitId,
        completedDate: normalizedDate,
        type: const Value('completed'),
        note: note != null ? Value(note) : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
  }

  /// Records a skip for a habit on a specific date.
  Future<void> skipForDate({
    required String habitId,
    required DateTime date,
  }) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);

    // Check for existing completion on this date
    final existing =
        await _completionDao.getCompletionForHabitOnDate(habitId, normalizedDate);
    if (existing != null) return; // Already has a record for this date

    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _completionDao.insertCompletion(
      HabitCompletionsCompanion.insert(
        id: id,
        habitId: habitId,
        completedDate: normalizedDate,
        type: const Value('skipped'),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
  }

  /// Removes a completion (soft-delete for undo).
  Future<void> removeCompletion(String completionId) async {
    await _completionDao.deleteCompletion(completionId, _hlcService);
    onMutation?.call();
  }

  // ─── Completion queries ───

  /// Watches all completions for a specific habit.
  Stream<List<HabitCompletionModel>> watchCompletionsForHabit(String habitId) {
    return _completionDao.watchCompletionsForHabit(habitId).map(
          (rows) => rows.map(_toCompletionModel).toList(),
        );
  }

  /// Watches today's completions across all habits.
  Stream<List<HabitCompletionModel>> watchTodayCompletions() {
    return _completionDao.watchCompletionsForDate(DateTime.now()).map(
          (rows) => rows.map(_toCompletionModel).toList(),
        );
  }

  // ─── Mappers ───

  HabitModel _toHabitModel(Habit row) {
    return HabitModel(
      id: row.id,
      title: row.title,
      emoji: row.emoji,
      frequency: row.frequency,
      weeklyTarget: row.weeklyTarget,
      graceDays: row.graceDays,
      maxSkipsPerWeek: row.maxSkipsPerWeek,
      timeOfDay: row.timeOfDay,
      linkedTaskId: row.linkedTaskId,
      sortOrder: row.sortOrder,
      isArchived: row.isArchived,
      createdAt: row.createdAt,
    );
  }

  HabitCompletionModel _toCompletionModel(HabitCompletion row) {
    return HabitCompletionModel(
      id: row.id,
      habitId: row.habitId,
      completedDate: row.completedDate,
      type: row.type,
      note: row.note,
    );
  }
}
