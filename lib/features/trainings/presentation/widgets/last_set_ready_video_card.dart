import 'dart:io';

import 'package:exom_app/core/theme/app_theme.dart';
import 'package:exom_app/core/theme/exom_icons.dart';
import 'package:exom_app/core/widgets/exom_band.dart';
import 'package:exom_app/core/widgets/exom_text_link.dart';
import 'package:exom_app/features/trainings/presentation/widgets/local_video_thumbnail.dart';
import 'package:exom_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Sketch `ultima-serie-video`, frame C: the last set's video, recorded or
/// chosen before the set is logged, in place of the reminder band. The clip's
/// first frame in a 3:4 box with its duration, «Vídeo listo», and the actions
/// «Repetir» ([onRetake]) and «Quitar» ([onRemove]). Nothing is queued here:
/// the page sends the video when the set is saved.
///
/// Set [joinsPrevious] when the card directly follows a ruled block (the
/// load columns), as [ExomBand] does.
class LastSetReadyVideoCard extends StatefulWidget {
  const LastSetReadyVideoCard({
    super.key,
    required this.file,
    required this.onRetake,
    required this.onRemove,
    this.previewFactory = createPlayerLocalVideoPreview,
    this.joinsPrevious = false,
  });

  final File file;

  /// Null disables the action (while a picker or the set sheet is open).
  final VoidCallback? onRetake;
  final VoidCallback? onRemove;
  final LocalVideoPreviewFactory previewFactory;
  final bool joinsPrevious;

  /// Thumbnail box of the sketch (`.u-vthumb`, 84 × 112).
  static const Size thumbnailSize = Size(84, 112);

  @override
  State<LastSetReadyVideoCard> createState() => _LastSetReadyVideoCardState();
}

class _LastSetReadyVideoCardState extends State<LastSetReadyVideoCard> {
  /// Duration of [LastSetReadyVideoCard.file] once its preview knows it.
  Duration? _duration;

  @override
  void didUpdateWidget(LastSetReadyVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file.path != widget.file.path) _duration = null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.exomPalette;
    final duration = _duration;
    final durationText = duration == null ? null : formatClipDuration(duration);
    final title = l10n.lastSetVideoReady;
    return ExomBand(
      key: const Key('last-set-ready-video'),
      joinsPrevious: widget.joinsPrevious,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                image: true,
                label: durationText == null
                    ? title
                    : l10n.lastSetVideoReadyWithDurationA11y(durationText),
                child: SizedBox(
                  width: LastSetReadyVideoCard.thumbnailSize.width,
                  height: LastSetReadyVideoCard.thumbnailSize.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LocalVideoThumbnail(
                        key: const Key('last-set-ready-video-thumbnail'),
                        file: widget.file,
                        previewFactory: widget.previewFactory,
                        width: LastSetReadyVideoCard.thumbnailSize.width,
                        height: LastSetReadyVideoCard.thumbnailSize.height,
                        onDuration: (value) {
                          if (mounted) setState(() => _duration = value);
                        },
                      ),
                      if (durationText != null)
                        PositionedDirectional(
                          end: 4,
                          bottom: 4,
                          child: ExcludeSemantics(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.background,
                                border: Border.all(color: palette.borderSoft),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                child: Text(
                                  durationText,
                                  key: const Key(
                                    'last-set-ready-video-duration',
                                  ),
                                  style: TextStyle(
                                    fontFamily: AppTheme.bodyFontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                    color: palette.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(ExomIcons.check, size: 18, color: palette.data),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontFamily: AppTheme.bodyFontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 24,
                      children: [
                        ExomTextLink(
                          key: const Key('last-set-ready-video-retake'),
                          label: l10n.lastSetVideoRetake,
                          onTap: widget.onRetake,
                        ),
                        ExomTextLink(
                          key: const Key('last-set-ready-video-remove'),
                          label: l10n.lastSetVideoRemove,
                          onTap: widget.onRemove,
                        ),
                      ],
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
