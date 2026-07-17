import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/music_sounds/boards/chime_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/cymbal_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/drum_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/guitar_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/piano_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/tambourine_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/triangle_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/xylophone_board.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument_kind.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class InstrumentPlayScreen extends StatefulWidget {
  const InstrumentPlayScreen({super.key, required this.instrument});

  final Instrument instrument;

  @override
  State<InstrumentPlayScreen> createState() => _InstrumentPlayScreenState();
}

class _InstrumentPlayScreenState extends State<InstrumentPlayScreen> {
  MusicNote? _activeNote;
  bool _didPrecacheBoardAssets = false;

  bool get _isDrum => widget.instrument.kind == InstrumentKind.drum;
  bool get _isGuitar => widget.instrument.kind == InstrumentKind.guitar;
  bool get _isXylophone => widget.instrument.kind == InstrumentKind.xylophone;
  bool get _usesWarmStage =>
      widget.instrument.kind == InstrumentKind.drum ||
      _isXylophone ||
      _isGuitar;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecacheBoardAssets) {
      return;
    }
    _didPrecacheBoardAssets = true;
    _precacheBoardAssets();
  }

  void _precacheBoardAssets() {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final targetWidth = (screenWidth * devicePixelRatio).ceil();

    final assets = switch (widget.instrument.kind) {
      InstrumentKind.tambourine => [
        _RasterAssetToPrecache(
          'assets/music/instruments/tef.png',
          width: (targetWidth * 0.55).ceil(),
        ),
      ],
      InstrumentKind.chime => [
        _RasterAssetToPrecache(
          'assets/music/instruments/chingirak.png',
          width: (targetWidth * 0.55).ceil(),
        ),
      ],
      InstrumentKind.xylophone => [
        _RasterAssetToPrecache(
          'assets/music/instruments/xylophone/tahta2.png',
          width: (targetWidth * 1.10).ceil(),
        ),
      ],
      InstrumentKind.guitar => [
        _RasterAssetToPrecache(
          'assets/music/instruments/gitar/gitar tahtas\u0131.png',
          width: (targetWidth * 1.15).ceil(),
        ),
      ],
      _ => const <_RasterAssetToPrecache>[],
    };

    for (final asset in assets) {
      precacheImage(
        ResizeImage(AssetImage(asset.path), width: asset.width),
        context,
      ).catchError((_) {});
    }
  }

  Future<void> _handleNoteTap(MusicNote note) async {
    setState(() => _activeNote = note);
    await context.read<AudioSettingsService>().playNote(
      note.frequency,
      assetKey: note.assetKey,
    );
  }

  Widget _buildBoard(MusicNote activeNote) {
    switch (widget.instrument.kind) {
      case InstrumentKind.chime:
        return ChimeBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.tambourine:
        return TambourineBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.xylophone:
        return XylophoneBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.piano:
        return PianoBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.drum:
        return DrumBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.cymbal:
        return CymbalBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.triangle:
        return TriangleBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.guitar:
        return GuitarBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final activeNote = _activeNote ?? widget.instrument.notes.first;
    final topBar = TopBar(
      title: widget.instrument.title,
      subtitle: null,
      showBack: true,
      centerTitle: true,
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
    );

    return Scaffold(
      backgroundColor: _usesWarmStage
          ? const Color(0xFFF4CB8D)
          : const Color(0xFFF7F1E8),
      body: Stack(
        children: [
          if (_usesWarmStage && !_isDrum)
            const Positioned.fill(child: _WarmStageBackground()),
          SafeArea(
            child: _usesWarmStage
                ? Stack(
                    children: [
                      Positioned.fill(
                        child: _isDrum
                            ? _buildBoard(activeNote)
                            : Padding(
                                padding: EdgeInsets.fromLTRB(
                                  0,
                                  _isXylophone ? 100 : (_isGuitar ? 92 : 92),
                                  0,
                                  (_isXylophone || _isGuitar) ? 20 : 8,
                                ),
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: _isXylophone
                                          ? 1580
                                          : (_isGuitar ? 1860 : 1920),
                                    ),
                                    child: _buildBoard(activeNote),
                                  ),
                                ),
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          (_isXylophone || _isGuitar) ? 18 : 28,
                          24,
                          24,
                        ),
                        child: topBar,
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      34,
                      AppSizes.screenPadding,
                      AppSizes.screenPadding,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 84,
                          top: 18,
                          child: FloatingMusicDecoration(
                            color: const Color(0xFFE9893B),
                            scale: 1.1,
                          ),
                        ),
                        Positioned(
                          right: 34,
                          top: 26,
                          child: FloatingMusicDecoration(
                            color: const Color(0xFF42A5D9),
                            scale: 1.15,
                          ),
                        ),
                        Column(
                          children: [
                            topBar,
                            const SizedBox(height: 18),
                            Expanded(
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 1120,
                                  ),
                                  child: _buildBoard(activeNote),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RasterAssetToPrecache {
  const _RasterAssetToPrecache(this.path, {required this.width});

  final String path;
  final int width;
}

class _WarmStageBackground extends StatelessWidget {
  const _WarmStageBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4CB8D), Color(0xFFF7D5A0), Color(0xFFF1C482)],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.02),
            radius: 0.90,
            colors: [Colors.white.withValues(alpha: 0.56), Colors.transparent],
          ),
        ),
      ),
    );
  }
}
