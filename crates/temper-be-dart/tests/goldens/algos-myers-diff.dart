// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:collection' as collection;

import 'package:temper_core/temper_core.dart' as temper;

final class Change<T> {
  final String type;
  final int leftIndex;
  final int rightIndex;
  final List<T> items;

  const Change(this.type, this.leftIndex, this.rightIndex, this.items);
}

final class Patch<T> {
  final List<Change<T>> changes;

  const Patch(this.changes);
}

const String ChangeTypeAddition = 'Addition';
const String ChangeTypeDeletion = 'Deletion';

String formatPatch(Patch<String> patch) {
  $init();
  var formatted = '';
  final List<Change<String>> changes = patch.changes;
  final int n = changes.length;
  var i = 0;
  while (i < n) {
    final Change<String> change = temper.listGet(changes, i);
    final String changeType = change.type;
    final List<String> items = change.items;
    final String prefix = changeType == ChangeTypeAddition
        ? '+'
        : changeType == ChangeTypeDeletion ? '-' : ' ';
    final int nItems = items.length;
    var j = 0;
    while (j < nItems) {
      final String item = temper.listGet(items, j);
      formatted = '$formatted$prefix$item\n';
      j = (j + 1).toSigned(32);
    }
    i = (i + 1).toSigned(32);
  }
  return formatted;
}

typedef Equivalence<T> = bool Function(T a, T b);
const String ChangeTypeUnchanged = 'Unchanged';

final class DiffPath {
  final int leftIndex;
  final int rightIndex;
  final String changeType;
  final DiffPath? previous;

  const DiffPath(
    this.leftIndex,
    this.rightIndex,
    this.changeType,
    this.previous,
  );
}

Patch<T> diff<T>(List<T> left, List<T> right, Equivalence<T> eq) {
  $init();
  final int leftLength = left.length;
  final int rightLength = right.length;
  final int reachedRowLength = (leftLength + 1).toSigned(32);
  final int reachedColLength = (rightLength + 1).toSigned(32);
  final reached =
      temper.BitVector(temper.int32Mul(reachedRowLength, reachedColLength));
  final costZeroEdges = collection.Queue<DiffPath?>();
  costZeroEdges.add(null);
  final costOneEdges = collection.Queue<DiffPath>();
  while (true) {
    final DiffPath? diffPath = !costZeroEdges.isEmpty
        ? temper.queueRemoveFirst(costZeroEdges)
        : !costOneEdges.isEmpty ? temper.queueRemoveFirst(costOneEdges) : null;
    int leftIndex;
    final int? subject = diffPath == null ? null : diffPath.leftIndex;
    leftIndex = subject == null ? 0 : subject;
    int rightIndex;
    final int? subject2 = diffPath == null ? null : diffPath.rightIndex;
    rightIndex = subject2 == null ? 0 : subject2;
    if (leftIndex == leftLength && rightIndex == rightLength) {
      final pathElements = <DiffPath>[];
      DiffPath? pathElement = diffPath;
      while (pathElement != null) {
        final DiffPath path = temper.cast<DiffPath>(pathElement);
        pathElements.add(path);
        pathElement = path.previous;
      }
      temper.listReverse(pathElements);
      var leftPatchIndex = 0;
      var rightPatchIndex = 0;
      final changes = <Change<T>>[];
      final int n = pathElements.length;
      var i = 0;
      int end;
      while (i < n) {
        final String changeType = temper.listGet(pathElements, i).changeType;
        end = (i + 1).toSigned(32);
        while (end < n &&
            changeType == temper.listGet(pathElements, end).changeType) {
          end = (end + 1).toSigned(32);
        }
        final int nItems = (end - i).toSigned(32);
        List<T> items;
        var nLeftItems = 0;
        var nRightItems = 0;
        if (changeType == ChangeTypeAddition) {
          items = temper.listSlice(
            right,
            rightPatchIndex,
            (rightPatchIndex + nItems).toSigned(32),
          );
          nRightItems = nItems;
        } else {
          items = temper.listSlice(
            left,
            leftPatchIndex,
            (leftPatchIndex + nItems).toSigned(32),
          );
          if (changeType == ChangeTypeUnchanged) {
            nRightItems = nItems;
          }
          nLeftItems = nItems;
        }
        changes.add(
          Change<T>(changeType, leftPatchIndex, rightPatchIndex, items),
        );
        leftPatchIndex = (leftPatchIndex + nLeftItems).toSigned(32);
        rightPatchIndex = (rightPatchIndex + nRightItems).toSigned(32);
        i = end;
      }
      return Patch<T>(List<Change<T>>.unmodifiable(changes));
    }
    if (leftIndex < leftLength) {
      if (rightIndex < rightLength) {
        final int sameReachedIndex = ((leftIndex + 1).toSigned(32) +
            temper.int32Mul((rightIndex + 1).toSigned(32), reachedRowLength)).toSigned(32);
        if (!reached[sameReachedIndex] &&
            eq(temper.listGet(left, leftIndex), temper.listGet(right, rightIndex))) {
          reached[sameReachedIndex] = true;
          costZeroEdges.add(
            DiffPath(
              (leftIndex + 1).toSigned(32),
              (rightIndex + 1).toSigned(32),
              ChangeTypeUnchanged,
              diffPath,
            ),
          );
        }
      }
      final int delReachedIndex = ((leftIndex + 1).toSigned(32) +
          temper.int32Mul(rightIndex, reachedRowLength)).toSigned(32);
      if (!reached[delReachedIndex]) {
        reached[delReachedIndex] = true;
        costOneEdges.add(
          DiffPath(
            (leftIndex + 1).toSigned(32),
            rightIndex,
            ChangeTypeDeletion,
            diffPath,
          ),
        );
      }
    }
    if (rightIndex < rightLength) {
      final int addReachedIndex = (leftIndex +
          temper.int32Mul((rightIndex + 1).toSigned(32), reachedRowLength)).toSigned(32);
      if (!reached[addReachedIndex]) {
        reached[addReachedIndex] = true;
        costOneEdges.add(
          DiffPath(
            leftIndex,
            (rightIndex + 1).toSigned(32),
            ChangeTypeAddition,
            diffPath,
          ),
        );
      }
    }
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(
    formatPatch(
      diff<String>(
        temper.stringSplit('Hello,\nWorld!', '\n'),
        temper.stringSplit('Hello,\nCosmos!', '\n'),
        (String a, String b) => a == b,
      ),
    ),
  );
}
