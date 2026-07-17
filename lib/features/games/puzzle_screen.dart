import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key});

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  static const int columns = 5;
  static const int rows = 3;
  static const int pieceCount = columns * rows;
  static const String imageAsset = 'assets/oyunlar/puzzle_1.webp';
  static const List<String> imageAssets = [
    'assets/oyunlar/puzzle_1.webp',
    'assets/oyunlar/Puzzle/puzzle 1.webp',
  ];

  late List<int?> boardSlots;
  late List<int> trayPieces;
  bool _didPrecache = false;
  bool _showHint = false;
  int _hintCount = 3;
  Timer? _hintTimer;
  int? _burstIndex;
  int _burstToken = 0;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_didPrecache) return;
    _didPrecache = true;

    for (final asset in imageAssets) {
      precacheImage(AssetImage(asset), context);
    }
  }

  void _resetGame() {
    _hintTimer?.cancel();
    boardSlots = List<int?>.filled(pieceCount, null);
    trayPieces = List<int>.generate(pieceCount, (i) => i)..shuffle();
    _showHint = false;
    _hintCount = 3;
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _useHint(AudioSettingsService audio) {
    if (_hintCount <= 0 || _showHint) return;

    audio.playTap();
    _hintTimer?.cancel();
    setState(() {
      _showHint = true;
      _hintCount--;
    });

    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _showHint = false;
      });
    });
  }

  void _moveToBoard(int piece, int targetIndex) {
    setState(() {
      final oldIndex = boardSlots.indexOf(piece);

      if (oldIndex != -1) {
        boardSlots[oldIndex] = null;
      } else {
        trayPieces.remove(piece);
      }

      final oldPiece = boardSlots[targetIndex];
      if (oldPiece != null && !trayPieces.contains(oldPiece)) {
        trayPieces.add(oldPiece);
        trayPieces.shuffle();
      }

      boardSlots[targetIndex] = piece;

      if (piece == targetIndex) {
        _burstIndex = targetIndex;
        _burstToken++;
      }
    });
  }

  void _moveToTray(int piece) {
    setState(() {
      final oldIndex = boardSlots.indexOf(piece);

      if (oldIndex != -1) {
        boardSlots[oldIndex] = null;
      }

      if (!trayPieces.contains(piece)) {
        trayPieces.add(piece);
        trayPieces.shuffle();
      }
    });
  }

  bool get _isSolved {
    for (int i = 0; i < pieceCount; i++) {
      if (boardSlots[i] != i) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: Column(
            children: [
              Row(
                children: [
                  BackButtonWidget(
                    onTap: () {
                      audio.playBack();
                      Navigator.of(context).pop();
                    },
                  ),
                  const Spacer(),
                  _HintButton(
                    isActive: _showHint,
                    remainingHints: _hintCount,
                    onTap: () => _useHint(audio),
                  ),
                  const SizedBox(width: 12),
                  if (_isSolved)
                    FilledButton(
                      onPressed: () {
                        audio.playTap();
                        setState(_resetGame);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9A18),
                      ),
                      child: const Text(
                        'Tekrar Oyna',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const trayHeight = 78.0;
                    const gapBetweenBoardAndTray = 26.0;

                    final boardAvailableWidth = constraints.maxWidth;
                    final boardAvailableHeight =
                        constraints.maxHeight -
                        trayHeight -
                        gapBetweenBoardAndTray;
                    final tileSize = math.min(
                      boardAvailableWidth / columns,
                      boardAvailableHeight / rows,
                    );
                    final boardWidth = tileSize * columns;
                    final boardHeight = tileSize * rows;

                    return Column(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: boardWidth,
                            height: boardHeight,
                            child: _PuzzleBoard(
                              boardSlots: boardSlots,
                              showHint: _showHint,
                              burstIndex: _burstIndex,
                              burstToken: _burstToken,
                              onAcceptPiece: (piece, index) {
                                audio.playTap();
                                _moveToBoard(piece, index);
                              },
                              onBurstFinished: () {
                                if (!mounted) return;
                                setState(() {
                                  _burstIndex = null;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: gapBetweenBoardAndTray),
                        SizedBox(
                          height: trayHeight,
                          width: constraints.maxWidth,
                          child: _PuzzleTrayBar(
                            pieces: trayPieces,
                            onReturnPiece: (piece) {
                              audio.playTap();
                              _moveToTray(piece);
                            },
                          ),
                        ),
                        const Spacer(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PuzzleBoard extends StatelessWidget {
  const _PuzzleBoard({
    required this.boardSlots,
    required this.showHint,
    required this.onAcceptPiece,
    required this.burstIndex,
    required this.burstToken,
    required this.onBurstFinished,
  });

  final List<int?> boardSlots;
  final bool showHint;
  final void Function(int piece, int index) onAcceptPiece;
  final int? burstIndex;
  final int burstToken;
  final VoidCallback onBurstFinished;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / _PuzzleScreenState.columns;
        final cellHeight = constraints.maxHeight / _PuzzleScreenState.rows;

        return Stack(
          children: [
            if (showHint)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(opacity: 0.22, child: _PuzzlePreviewImage()),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF505050), width: 1.2),
              ),
              child: Column(
                children: List.generate(_PuzzleScreenState.rows, (row) {
                  return Expanded(
                    child: Row(
                      children: List.generate(_PuzzleScreenState.columns, (
                        col,
                      ) {
                        final index = (row * _PuzzleScreenState.columns) + col;
                        final piece = boardSlots[index];

                        return Expanded(
                          child: DragTarget<int>(
                            onWillAcceptWithDetails: (_) => true,
                            onAcceptWithDetails: (details) {
                              onAcceptPiece(details.data, index);
                            },
                            builder: (context, candidateData, rejectedData) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: candidateData.isNotEmpty
                                      ? const Color(0xFFEAF7FF)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: const Color(0xFF616161),
                                    width: 0.6,
                                  ),
                                ),
                                child: piece == null
                                    ? const SizedBox.expand()
                                    : _PuzzlePiece(piece: piece),
                              );
                            },
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
            if (burstIndex != null)
              _ConfettiBurst(
                key: ValueKey('burst_$burstToken'),
                center: Offset(
                  ((burstIndex! % _PuzzleScreenState.columns) * cellWidth) +
                      (cellWidth / 2),
                  ((burstIndex! ~/ _PuzzleScreenState.columns) * cellHeight) +
                      (cellHeight / 2),
                ),
                size: Size(constraints.maxWidth, constraints.maxHeight),
                onFinished: onBurstFinished,
              ),
          ],
        );
      },
    );
  }
}

class _HintButton extends StatelessWidget {
  const _HintButton({
    required this.isActive,
    required this.remainingHints,
    required this.onTap,
  });

  final bool isActive;
  final int remainingHints;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEnabled = remainingHints > 0 && !isActive;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isActive
                  ? const [Color(0xFF6FD96B), Color(0xFF31A84E)]
                  : isEnabled
                  ? const [Color(0xFF5BC0FF), Color(0xFF248FF0)]
                  : const [Color(0xFFB7C0CA), Color(0xFF7D8792)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26325D8F),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 7),
              Text(
                'Ipucu $remainingHints',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  shadows: const [
                    Shadow(
                      color: Color(0x55324B71),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PuzzlePreviewImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _PuzzleScreenState.imageAsset,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          _PuzzleScreenState.imageAssets[1],
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFFFFF1F1)),
            );
          },
        );
      },
    );
  }
}

class _PuzzleTrayBar extends StatelessWidget {
  const _PuzzleTrayBar({required this.pieces, required this.onReturnPiece});

  final List<int> pieces;
  final ValueChanged<int> onReturnPiece;

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => !pieces.contains(details.data),
      onAcceptWithDetails: (details) => onReturnPiece(details.data),
      builder: (context, candidateData, rejectedData) {
        return _PuzzleTrayContent(pieces: pieces, onReturnPiece: onReturnPiece);
      },
    );
  }
}

class _PuzzleTrayContent extends StatefulWidget {
  const _PuzzleTrayContent({required this.pieces, required this.onReturnPiece});

  final List<int> pieces;
  final ValueChanged<int> onReturnPiece;

  @override
  State<_PuzzleTrayContent> createState() => _PuzzleTrayContentState();
}

class _PuzzleTrayContentState extends State<_PuzzleTrayContent> {
  static const double _pieceSize = 56;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollRight() {
    if (!_scrollController.hasClients) return;

    final currentOffset = _scrollController.offset;
    final maxOffset = _scrollController.position.maxScrollExtent;
    final nextOffset = currentOffset >= maxOffset
        ? 0.0
        : math.min(currentOffset + 260, maxOffset);

    _scrollController.animateTo(
      nextOffset,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  double _pieceAngle(int piece) {
    final steps = [-0.08, -0.04, 0.03, 0.07, -0.02, 0.05];
    return steps[piece % steps.length];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: ClipRect(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 52),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: widget.pieces.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final piece = widget.pieces[index];

                    return Transform.rotate(
                      angle: _pieceAngle(piece),
                      child: SizedBox.square(
                        dimension: _pieceSize,
                        child: _PuzzlePiece(piece: piece),
                      ),
                    );
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _scrollRight,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFA12C),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33FF9A18),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PuzzlePiece extends StatelessWidget {
  const _PuzzlePiece({required this.piece});

  final int piece;

  @override
  Widget build(BuildContext context) {
    return Draggable<int>(
      data: piece,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox.square(
          dimension: 78,
          child: _PieceShell(child: _PieceImage(piece: piece)),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.25,
        child: _PieceShell(child: _PieceImage(piece: piece)),
      ),
      child: _PieceShell(child: _PieceImage(piece: piece)),
    );
  }
}

class _PieceShell extends StatelessWidget {
  const _PieceShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(child: child);
  }
}

class _PieceImage extends StatelessWidget {
  const _PieceImage({required this.piece});

  final int piece;

  @override
  Widget build(BuildContext context) {
    final row = piece ~/ _PuzzleScreenState.columns;
    final col = piece % _PuzzleScreenState.columns;

    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: w * _PuzzleScreenState.columns,
            maxWidth: w * _PuzzleScreenState.columns,
            minHeight: h * _PuzzleScreenState.rows,
            maxHeight: h * _PuzzleScreenState.rows,
            child: Transform.translate(
              offset: Offset(-col * w, -row * h),
              child: Image.asset(
                _PuzzleScreenState.imageAsset,
                width: w * _PuzzleScreenState.columns,
                height: h * _PuzzleScreenState.rows,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _PuzzleFallbackImage(
                    width: w * _PuzzleScreenState.columns,
                    height: h * _PuzzleScreenState.rows,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PuzzleFallbackImage extends StatelessWidget {
  const _PuzzleFallbackImage({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _PuzzleScreenState.imageAssets[1],
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFFFF1F1),
        );
      },
    );
  }
}

class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst({
    super.key,
    required this.center,
    required this.size,
    required this.onFinished,
  });

  final Offset center;
  final Size size;
  final VoidCallback onFinished;

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 850),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            widget.onFinished();
          }
        });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: widget.size,
            painter: _ConfettiPainter(
              progress: _controller.value,
              center: widget.center,
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.center});

  final double progress;
  final Offset center;

  static const List<Color> _colors = [
    Color(0xFFFFA12C),
    Color(0xFFFF5B5B),
    Color(0xFF5BC0FF),
    Color(0xFF7ED957),
    Color(0xFFFFD93D),
    Color(0xFFB07CFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final fade = 1 - Curves.easeIn.transform(progress);
    final gravity = progress * 46;

    for (int i = 0; i < 26; i++) {
      final angle = (math.pi * 2 * i) / 26;
      final speed = 18 + (i % 6) * 7.0;
      final distance = Curves.easeOut.transform(progress) * (46 + speed);
      final dx = math.cos(angle) * distance;
      final dy = (math.sin(angle) * distance) + gravity;
      final rectCenter = Offset(center.dx + dx, center.dy + dy);

      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: fade);

      canvas.save();
      canvas.translate(rectCenter.dx, rectCenter.dy);
      canvas.rotate(angle + (progress * 5));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 8, height: 5),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.center != center;
  }
}
