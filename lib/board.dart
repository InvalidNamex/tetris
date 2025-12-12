import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tetris/piece.dart';
import 'package:tetris/values.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pixel widget representing a single cell in the game board
class Pixel extends StatelessWidget {
  final Color color;
  final bool isEmpty;

  const Pixel({super.key, required this.color, this.isEmpty = false});

  @override
  Widget build(BuildContext context) {
    // Empty cells are invisible (transparent)
    if (isEmpty) {
      return Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }

    // Tetromino blocks: neon border, no fill
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.transparent, // No fill
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          // Outer glow
          BoxShadow(
            color: color.withValues(alpha: 0.8),
            blurRadius: 8,
            spreadRadius: 1,
          ),
          // Inner glow
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
    );
  }
}

/// Main game board widget
class GameBoard extends StatefulWidget {
  const GameBoard({super.key});

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  // Game board grid: stores the color of each cell
  List<List<Tetromino?>> gameBoard = List.generate(
    rowCount,
    (_) => List.generate(columnCount, (_) => null),
  );

  // Current falling piece
  Piece currentPiece = Piece(type: Tetromino.T);

  // Next piece
  Piece nextPiece = Piece(type: Tetromino.L);

  // Game state
  bool isGameOver = false;
  bool isPlaying = false;
  int score = 0;
  int highScore = 0;
  Timer? gameTimer;

  // Game speed in milliseconds
  int gameSpeed = 500;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      highScore = prefs.getInt('highScore') ?? 0;
    });
  }

  Future<void> _updateHighScore() async {
    if (score > highScore) {
      setState(() {
        highScore = score;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('highScore', highScore);
    }
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  /// Start a new game
  void startGame() {
    // Reset game board
    gameBoard = List.generate(
      rowCount,
      (_) => List.generate(columnCount, (_) => null),
    );
    score = 0;
    isGameOver = false;
    isPlaying = true;
    gameSpeed = 500;

    // Create first piece
    currentPiece = getRandomPiece();
    currentPiece.initializePiece();

    // Create next piece
    nextPiece = getRandomPiece();
    nextPiece.initializePiece();

    // Start game loop
    gameTimer?.cancel();
    gameTimer = Timer.periodic(Duration(milliseconds: gameSpeed), (timer) {
      setState(() {
        // Clear previous position
        moveDown();
      });
    });
  }

  /// Get a random Tetromino piece
  Piece getRandomPiece() {
    final random = Random();
    Tetromino randomType =
        Tetromino.values[random.nextInt(Tetromino.values.length)];
    return Piece(type: randomType);
  }

  /// Move the current piece down
  void moveDown() {
    if (!checkCollision(Direction.down)) {
      currentPiece.movePiece(columnCount);
    } else {
      // Land the piece
      landPiece();
    }
  }

  /// Move the current piece left
  void moveLeft() {
    if (!checkCollision(Direction.left)) {
      setState(() {
        currentPiece.movePiece(-1);
      });
    }
  }

  /// Move the current piece right
  void moveRight() {
    if (!checkCollision(Direction.right)) {
      setState(() {
        currentPiece.movePiece(1);
      });
    }
  }

  /// Rotate the current piece
  void rotatePiece() {
    if (!checkRotationCollision()) {
      setState(() {
        currentPiece.rotate();
      });
    }
  }

  /// Hard drop the piece
  void hardDrop() {
    while (!checkCollision(Direction.down)) {
      currentPiece.movePiece(columnCount);
    }
    setState(() {
      landPiece();
    });
  }

  /// Check collision in a direction
  bool checkCollision(Direction direction) {
    for (int pos in currentPiece.position) {
      int row = pos ~/ columnCount;
      int col = pos % columnCount;

      int newRow = row;
      int newCol = col;

      switch (direction) {
        case Direction.down:
          newRow = row + 1;
          break;
        case Direction.left:
          newCol = col - 1;
          break;
        case Direction.right:
          newCol = col + 1;
          break;
      }

      // Check boundaries
      if (newRow >= rowCount) return true;
      if (newCol < 0 || newCol >= columnCount) return true;

      // Check collision with landed pieces
      if (newRow >= 0 && gameBoard[newRow][newCol] != null) return true;
    }
    return false;
  }

  /// Check if rotation would cause collision
  bool checkRotationCollision() {
    // Save current state
    int originalRotation = currentPiece.rotationState;
    List<int> originalPosition = List.from(currentPiece.position);

    // Try rotation
    currentPiece.rotationState = (currentPiece.rotationState + 1) % 4;
    List<int> rotatedPosition = currentPiece.getRotatedPosition();

    // Check each position
    for (int pos in rotatedPosition) {
      int row = pos ~/ columnCount;
      int col = pos % columnCount;

      // Check boundaries
      if (row >= rowCount || col < 0 || col >= columnCount) {
        currentPiece.rotationState = originalRotation;
        currentPiece.position = originalPosition;
        return true;
      }

      // Check collision with landed pieces
      if (row >= 0 && gameBoard[row][col] != null) {
        currentPiece.rotationState = originalRotation;
        currentPiece.position = originalPosition;
        return true;
      }
    }

    // Check if piece "wraps" around the screen (splits)
    if (!piecePositionIsValid(rotatedPosition)) {
      currentPiece.rotationState = originalRotation;
      currentPiece.position = originalPosition;
      return true;
    }

    // Restore original state (we'll rotate properly in rotatePiece)
    currentPiece.rotationState = originalRotation;
    currentPiece.position = originalPosition;
    return false;
  }

  /// Check if piece position is valid (not wrapping around screen)
  /// This detects when a piece appears to "split" across the screen
  bool piecePositionIsValid(List<int> positions) {
    // Get all the column positions
    List<int> cols = positions.map((pos) => pos % columnCount).toList();

    // Check if piece wraps around: if we have columns on both far left (0,1,2)
    // and far right (7,8,9), the piece is wrapping
    bool hasLeftEdge = cols.any((col) => col <= 1);
    bool hasRightEdge = cols.any((col) => col >= columnCount - 2);

    // If piece has blocks on both edges, it's wrapping (invalid)
    if (hasLeftEdge && hasRightEdge) {
      // Check the actual column span - if it's too wide, it's wrapping
      int minCol = cols.reduce((a, b) => a < b ? a : b);
      int maxCol = cols.reduce((a, b) => a > b ? a : b);

      // If the span is greater than 4 (widest piece is I-piece = 4 blocks),
      // then it's definitely wrapping
      if (maxCol - minCol >= 4) {
        return false;
      }
    }

    return true;
  }

  /// Land the current piece and check for line clears
  void landPiece() {
    // Add piece to game board
    for (int pos in currentPiece.position) {
      if (pos >= 0) {
        int row = pos ~/ columnCount;
        int col = pos % columnCount;
        if (row >= 0 && row < rowCount && col >= 0 && col < columnCount) {
          gameBoard[row][col] = currentPiece.type;
        }
      }
    }

    // Check for line clears
    clearLines();

    // Check for game over
    if (checkGameOver()) {
      gameOver();
      return;
    }

    // Spawn next piece
    currentPiece = nextPiece;
    currentPiece.initializePiece();
    nextPiece = getRandomPiece();
    nextPiece.initializePiece();
  }

  /// Clear completed lines
  void clearLines() {
    int linesCleared = 0;

    for (int row = rowCount - 1; row >= 0; row--) {
      bool isLineFull = true;
      for (int col = 0; col < columnCount; col++) {
        if (gameBoard[row][col] == null) {
          isLineFull = false;
          break;
        }
      }

      if (isLineFull) {
        linesCleared++;
        // Remove the line and add empty line at top
        gameBoard.removeAt(row);
        gameBoard.insert(0, List.generate(columnCount, (_) => null));
        row++; // Check same row again (since rows shifted down)
      }
    }

    // Update score
    if (linesCleared > 0) {
      score += linesCleared * 100 * linesCleared; // Bonus for multiple lines
      _updateHighScore();
    }
  }

  /// Check if game is over (pieces stacked to top)
  bool checkGameOver() {
    // Check if any cell in the top row has a piece
    for (int col = 0; col < columnCount; col++) {
      if (gameBoard[0][col] != null) return true;
    }
    return false;
  }

  /// Handle game over
  void gameOver() {
    gameTimer?.cancel();
    isGameOver = true;
    isPlaying = false;
  }

  /// Get color for a specific position on the board
  Color getColorAt(int row, int col) {
    int index = row * columnCount + col;

    // Check if current piece occupies this position
    if (currentPiece.position.contains(index)) {
      return tetrominoColors[currentPiece.type]!;
    }

    // Check if landed piece occupies this position
    if (gameBoard[row][col] != null) {
      return tetrominoColors[gameBoard[row][col]]!;
    }

    // Empty cell - return transparent
    return Colors.transparent;
  }

  /// Check if a cell is empty
  bool isCellEmpty(int row, int col) {
    int index = row * columnCount + col;

    // Check if current piece occupies this position
    if (currentPiece.position.contains(index)) {
      return false;
    }

    // Check if landed piece occupies this position
    if (gameBoard[row][col] != null) {
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent && isPlaying && !isGameOver) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            moveLeft();
          } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            moveRight();
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            moveDown();
            setState(() {});
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            rotatePiece();
          } else if (event.logicalKey == LogicalKeyboardKey.space) {
            hardDrop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
              ),
            ),
            // Background Overlay for readability
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),

            // Main Content
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Score and Next Piece
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 24.0,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Score Panel
                            Expanded(
                              child: _buildGlassContainer(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'SCORE',
                                      style: TextStyle(
                                        color: Colors.cyanAccent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.cyan,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '$score',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.white,
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Best Score Panel
                            Expanded(
                              child: _buildGlassContainer(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'BEST',
                                      style: TextStyle(
                                        color: Colors.amberAccent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.amber,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '$highScore',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.white,
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Next Piece Panel
                            Expanded(
                              child: _buildGlassContainer(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'NEXT',
                                      style: TextStyle(
                                        color: Colors.purpleAccent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.purple,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: Center(
                                        child: _buildNextPiecePreview(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Game Board Area
                    Expanded(
                      child: Center(
                        child: _buildGlassContainer(
                          padding: const EdgeInsets.all(10),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                              color: Colors.black.withOpacity(0.3),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: SizedBox(
                                width: 250,
                                height: 500,
                                child: GridView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: rowCount * columnCount,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columnCount,
                                      ),
                                  itemBuilder: (context, index) {
                                    int row = index ~/ columnCount;
                                    int col = index % columnCount;
                                    bool empty = isCellEmpty(row, col);
                                    return Pixel(
                                      color: getColorAt(row, col),
                                      isEmpty: empty,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Game Over / Start Controls
                    if (isGameOver || !isPlaying)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          children: [
                            if (isGameOver)
                              Text(
                                'GAME OVER',
                                style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(color: Colors.red, blurRadius: 20),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: startGame,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.blueAccent,
                                      Colors.purpleAccent,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blueAccent.withOpacity(0.6),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  isGameOver ? 'PLAY AGAIN' : 'START GAME',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Touch Controls
                    if (isPlaying && !isGameOver)
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildNeonControlButton(
                              Icons.arrow_left,
                              moveLeft,
                              Colors.cyan,
                            ),
                            _buildNeonControlButton(
                              Icons.rotate_right,
                              rotatePiece,
                              Colors.purple,
                            ),
                            _buildNeonControlButton(
                              Icons.arrow_right,
                              moveRight,
                              Colors.cyan,
                            ),
                            _buildNeonControlButton(Icons.arrow_drop_down, () {
                              moveDown();
                              setState(() {});
                            }, Colors.blue),
                            _buildNeonControlButton(
                              Icons.vertical_align_bottom,
                              hardDrop,
                              Colors.red,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper for Glassmorphism containers
  Widget _buildGlassContainer({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child:
          child, // Removed BackdropFilter for performance, add back if needed
    );
  }

  /// Build a Neon styled control button
  Widget _buildNeonControlButton(
    IconData icon,
    VoidCallback onPressed,
    Color color,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.8), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }

  /// Build next piece preview
  Widget _buildNextPiecePreview() {
    if (!isPlaying) return const SizedBox();

    return SizedBox(
      width: 60,
      height: 60,
      child: CustomPaint(painter: NextPiecePainter(nextPiece.type)),
    );
  }
}

/// Direction enum for movement
enum Direction { down, left, right }

/// Custom painter for next piece preview
class NextPiecePainter extends CustomPainter {
  final Tetromino type;

  NextPiecePainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tetrominoColors[type]!
      ..style = PaintingStyle.fill;

    final cellSize = size.width / 4;
    List<Offset> positions = [];

    switch (type) {
      case Tetromino.L:
        positions = [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(2, 0)];
        break;
      case Tetromino.J:
        positions = [Offset(0, 0), Offset(0, 1), Offset(1, 1), Offset(2, 1)];
        break;
      case Tetromino.I:
        positions = [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(3, 1)];
        break;
      case Tetromino.O:
        positions = [Offset(1, 0), Offset(2, 0), Offset(1, 1), Offset(2, 1)];
        break;
      case Tetromino.S:
        positions = [Offset(1, 0), Offset(2, 0), Offset(0, 1), Offset(1, 1)];
        break;
      case Tetromino.Z:
        positions = [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(2, 1)];
        break;
      case Tetromino.T:
        positions = [Offset(1, 0), Offset(0, 1), Offset(1, 1), Offset(2, 1)];
        break;
    }

    for (var pos in positions) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            pos.dx * cellSize,
            pos.dy * cellSize,
            cellSize - 2,
            cellSize - 2,
          ),
          Radius.circular(3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
