import 'package:flutter/material.dart';

/// Grid dimensions for the Tetris game board
const int columnCount = 10;
const int rowCount = 20;

/// All 7 Tetromino types
enum Tetromino { L, J, I, O, S, Z, T }

/// Colors for each Tetromino type
const Map<Tetromino, Color> tetrominoColors = {
  Tetromino.L: Color(0xFFFF971C), // Orange
  Tetromino.J: Color(0xFF0341AE), // Blue
  Tetromino.I: Color(0xFF72CB3B), // Green
  Tetromino.O: Color(0xFFFFE500), // Yellow
  Tetromino.S: Color(0xFFFF3213), // Red
  Tetromino.Z: Color(0xFF8B00FF), // Purple
  Tetromino.T: Color(0xFFFF50BC), // Pink
};
