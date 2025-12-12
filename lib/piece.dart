import 'package:tetris/values.dart';

/// Represents a Tetris piece (Tetromino) with position and rotation
class Piece {
  Tetromino type;
  int rotationState = 0;
  List<int> position = [];

  Piece({required this.type});

  /// Initialize the starting position for each piece type at top center
  void initializePiece() {
    switch (type) {
      case Tetromino.L:
        // L-shape: 3 blocks horizontal, 1 block down on the right
        //   0 1 2
        //       3
        position = [0, 1, 2, columnCount + 2];
        break;
      case Tetromino.J:
        // J-shape: 3 blocks horizontal, 1 block down on the left
        //   0 1 2
        //   3
        position = [0, 1, 2, columnCount];
        break;
      case Tetromino.I:
        // I-shape: 4 blocks horizontal
        position = [0, 1, 2, 3];
        break;
      case Tetromino.O:
        position = [0, 1, columnCount, columnCount + 1];
        break;
      case Tetromino.S:
        position = [0, 1, columnCount - 1, columnCount];
        break;
      case Tetromino.Z:
        position = [-1, 0, columnCount, columnCount + 1];
        break;
      case Tetromino.T:
        position = [-1, 0, 1, columnCount];
        break;
    }

    // Move piece to center of board
    position = position.map((p) => p + 4).toList();
  }

  /// Move piece in a direction (down = columnCount, left = -1, right = +1)
  void movePiece(int direction) {
    position = position.map((p) => p + direction).toList();
  }

  /// Get the rotated position without modifying the piece
  List<int> getRotatedPosition() {
    List<int> newPosition = [];
    int pivot = position[1]; // Use second block as pivot point

    switch (type) {
      case Tetromino.L:
        switch (rotationState) {
          case 0:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + columnCount,
              pivot + columnCount + 1,
            ];
            break;
          case 1:
            newPosition = [
              pivot - 1,
              pivot,
              pivot + 1,
              pivot + columnCount - 1,
            ];
            break;
          case 2:
            newPosition = [
              pivot - columnCount - 1,
              pivot - columnCount,
              pivot,
              pivot + columnCount,
            ];
            break;
          case 3:
            newPosition = [
              pivot - columnCount + 1,
              pivot - 1,
              pivot,
              pivot + 1,
            ];
            break;
        }
        break;

      case Tetromino.J:
        switch (rotationState) {
          case 0:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + columnCount,
              pivot + columnCount - 1,
            ];
            break;
          case 1:
            newPosition = [
              pivot - columnCount - 1,
              pivot - 1,
              pivot,
              pivot + 1,
            ];
            break;
          case 2:
            newPosition = [
              pivot - columnCount + 1,
              pivot - columnCount,
              pivot,
              pivot + columnCount,
            ];
            break;
          case 3:
            newPosition = [
              pivot - 1,
              pivot,
              pivot + 1,
              pivot + columnCount + 1,
            ];
            break;
        }
        break;

      case Tetromino.I:
        switch (rotationState) {
          case 0:
            newPosition = [pivot - 1, pivot, pivot + 1, pivot + 2];
            break;
          case 1:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + columnCount,
              pivot + columnCount * 2,
            ];
            break;
          case 2:
            newPosition = [pivot - 2, pivot - 1, pivot, pivot + 1];
            break;
          case 3:
            newPosition = [
              pivot - columnCount * 2,
              pivot - columnCount,
              pivot,
              pivot + columnCount,
            ];
            break;
        }
        break;

      case Tetromino.O:
        // O-piece doesn't rotate
        newPosition = List.from(position);
        break;

      case Tetromino.S:
        switch (rotationState) {
          case 0:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + 1,
              pivot + columnCount + 1,
            ];
            break;
          case 1:
            newPosition = [
              pivot + 1,
              pivot,
              pivot + columnCount,
              pivot + columnCount - 1,
            ];
            break;
          case 2:
            newPosition = [
              pivot - columnCount - 1,
              pivot - 1,
              pivot,
              pivot + columnCount,
            ];
            break;
          case 3:
            newPosition = [
              pivot - columnCount + 1,
              pivot - columnCount,
              pivot,
              pivot - 1,
            ];
            break;
        }
        break;

      case Tetromino.Z:
        switch (rotationState) {
          case 0:
            newPosition = [
              pivot - columnCount + 1,
              pivot,
              pivot + 1,
              pivot + columnCount,
            ];
            break;
          case 1:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + 1,
              pivot + columnCount + 1,
            ];
            break;
          case 2:
            newPosition = [
              pivot,
              pivot - 1,
              pivot + columnCount - 1,
              pivot - columnCount,
            ];
            break;
          case 3:
            newPosition = [
              pivot - columnCount - 1,
              pivot - 1,
              pivot,
              pivot + columnCount,
            ];
            break;
        }
        break;

      case Tetromino.T:
        switch (rotationState) {
          case 0:
            newPosition = [pivot - columnCount, pivot - 1, pivot, pivot + 1];
            break;
          case 1:
            newPosition = [
              pivot - columnCount,
              pivot,
              pivot + 1,
              pivot + columnCount,
            ];
            break;
          case 2:
            newPosition = [pivot - 1, pivot, pivot + 1, pivot + columnCount];
            break;
          case 3:
            newPosition = [
              pivot - columnCount,
              pivot - 1,
              pivot,
              pivot + columnCount,
            ];
            break;
        }
        break;
    }

    return newPosition;
  }

  /// Rotate the piece to the next rotation state
  void rotate() {
    rotationState = (rotationState + 1) % 4;
    position = getRotatedPosition();
  }
}
