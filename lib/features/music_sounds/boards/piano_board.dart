import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class PianoBoard extends StatelessWidget {
  const PianoBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  static const List<double> _blackKeyFractions = [
    0.145,
    0.285,
    0.565,
    0.705,
    0.845,
  ];

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 2.12,
      skyTop: const Color(0xFF6E86FF),
      skyBottom: const Color(0xFFA9D7FF),
      fieldTop: const Color(0xFFFFE7B8),
      fieldBottom: const Color(0xFFE6A75B),
      pathColor: const Color(0xFFFFF1CA),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shellWidth = constraints.maxWidth * 0.9;
          final shellHeight = constraints.maxHeight * 0.72;
          final blackKeyHeight = shellHeight * 0.42;

          return Stack(
            children: [
              Positioned(
                left: 28,
                top: 26,
                child: FloatingMusicDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              Positioned(
                right: 36,
                top: 30,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFFFF0A6).withValues(alpha: 0.85),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.34),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    width: shellWidth,
                    height: shellHeight,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF705E), Color(0xFFFFB94E)],
                      ),
                      borderRadius: BorderRadius.circular(34),
                      border: Border.all(
                        color: const Color(0xFFFFD8A2),
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC46822).withValues(alpha: 0.32),
                          blurRadius: 24,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: List.generate(4, (index) {
                                    final colors = [
                                      const Color(0xFF73DE7A),
                                      const Color(0xFF74C6FF),
                                      const Color(0xFFFFE066),
                                      const Color(0xFFFF8CB0),
                                    ];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: index == 3 ? 0 : 8,
                                      ),
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: colors[index],
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: colors[index].withValues(
                                                alpha: 0.35,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              Container(
                                width: 76,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD788),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: List.generate(
                                    4,
                                    (index) => Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF39A2E).withValues(
                                          alpha: 0.95 - (index * 0.12),
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFC75D),
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFE5AE).withValues(
                                      alpha: 0.58,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 4),
                                    spreadRadius: -6,
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                                child: LayoutBuilder(
                                  builder: (context, keyConstraints) {
                                    return Stack(
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: instrument.notes.map((note) {
                                            final isActive = note == activeNote;
                                            return Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 2,
                                                    ),
                                                child: GestureDetector(
                                                  onTap: () => onNoteTap(note),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 180,
                                                    ),
                                                    curve: Curves.easeOutCubic,
                                                    transform:
                                                        Matrix4.translationValues(
                                                          0,
                                                          isActive ? 6 : 0,
                                                          0,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: isActive
                                                            ? const [
                                                                Color(
                                                                  0xFFFFF8CD,
                                                                ),
                                                                Color(
                                                                  0xFFFFE38C,
                                                                ),
                                                              ]
                                                            : const [
                                                                Colors.white,
                                                                Color(
                                                                  0xFFF1F4FA,
                                                                ),
                                                              ],
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            18,
                                                          ),
                                                      border: Border.all(
                                                        color: const Color(
                                                          0xFFD7DEEA,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: isActive
                                                              ? const Color(
                                                                  0xFFFFD561,
                                                                ).withValues(
                                                                  alpha: 0.42,
                                                                )
                                                              : Colors.black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.08,
                                                                    ),
                                                          blurRadius: isActive
                                                              ? 14
                                                              : 8,
                                                          offset: const Offset(
                                                            0,
                                                            6,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                        ..._blackKeyFractions.map((fraction) {
                                          return Positioned(
                                            left:
                                                keyConstraints.maxWidth *
                                                    fraction -
                                                15,
                                            top: 0,
                                            child: IgnorePointer(
                                              child: Container(
                                                width: 30,
                                                height: blackKeyHeight,
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Color(0xFF434D61),
                                                          Color(0xFF111821),
                                                        ],
                                                      ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withValues(
                                                            alpha: 0.22,
                                                          ),
                                                      blurRadius: 8,
                                                      offset: const Offset(
                                                        0,
                                                        4,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
