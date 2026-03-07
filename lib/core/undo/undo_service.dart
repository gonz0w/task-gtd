import 'dart:collection';

import 'package:task_gtd/core/undo/undo_action.dart';

/// Manages a stack of [UndoAction]s with configurable max depth.
///
/// Both the snackbar "Undo" button and Ctrl+Z operate on this shared stack.
/// Actions are pushed after each destructive mutation and popped on undo.
class UndoService {
  UndoService({this.maxDepth = 30});

  /// Maximum number of undo actions to retain.
  final int maxDepth;

  final _stack = Queue<UndoAction>();

  /// Records an action on the undo stack.
  ///
  /// If the stack exceeds [maxDepth], the oldest action is removed.
  void record(UndoAction action) {
    _stack.addLast(action);
    if (_stack.length > maxDepth) {
      _stack.removeFirst();
    }
  }

  /// Pops and executes the most recent undo action.
  ///
  /// Returns the action that was undone (for snackbar message), or null
  /// if the stack is empty.
  Future<UndoAction?> undo() async {
    if (_stack.isEmpty) return null;
    final action = _stack.removeLast();
    await action.undo();
    return action;
  }

  /// Whether there are actions available to undo.
  bool get canUndo => _stack.isNotEmpty;

  /// Number of actions currently on the stack.
  int get stackSize => _stack.length;

  /// Clears all actions from the stack.
  void clear() => _stack.clear();
}
