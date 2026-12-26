import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/models/tiktok_video.dart';
import '../../../core/services/device_service.dart';
import '../../../core/services/download_queue_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// How good the pictures shall be: the best there is, unless the user wants
/// smaller files. Short enough to stand beside the start button; what it opens
/// says more.
class QualityButton extends StatelessWidget {
  const QualityButton({super.key, required this.queue});

  final DownloadQueueService queue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = queue.bestQuality;
    final chosen = _chosen;
    final label = chosen != null
        ? _choiceName(l10n, chosen)
        : best == null
            ? l10n.qualityBestShort
            : _name(best);
    return Tooltip(
      message: l10n.qualityTitle,
      child: OutlinedButton(
        key: const Key('quality'),
        onPressed: () => _open(context),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, maxLines: 1),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  VideoQuality? get _chosen => queue.qualities
      .where((quality) => quality.res == queue.quality)
      .firstOrNull;

  bool get _single => queue.videos.length == 1;

  Future<void> _open(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        // Or a phone on its side would show two of them.
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final best = queue.bestQuality;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.qualityTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _buildChoice(
                  context,
                  best == null
                      ? l10n.qualityBest
                      : l10n.qualityBestIs(_name(best)),
                  best,
                  chosen: _chosen == null,
                  onChosen: () => queue.chooseQuality(null),
                ),
                for (final quality in queue.qualities)
                  _buildChoice(
                    context,
                    _choiceName(l10n, quality),
                    quality,
                    chosen: quality == _chosen,
                    onChosen: () => queue.chooseQuality(quality),
                  ),
              ],
            ),
          );
        },
      );

  Widget _buildChoice(
    BuildContext context,
    String name,
    VideoQuality? quality, {
    required bool chosen,
    required VoidCallback onChosen,
  }) {
    final colors = context.colors;
    final size = _single ? _size(context, quality?.size) : null;
    return ListTile(
      visualDensity: VisualDensity.compact,
      selected: chosen,
      selectedColor: colors.text,
      leading: chosen
          ? Icon(Icons.check_rounded, color: colors.cyan)
          : const SizedBox(width: 24),
      title: Text(name),
      trailing: size == null
          ? null
          : Text(size, style: TextStyle(fontSize: 14, color: colors.muted)),
      onTap: () {
        Navigator.of(context).pop();
        onChosen();
        playCue(Cue.select);
      },
    );
  }

  /// In a list, a quality is a limit: not every video has it.
  String _choiceName(AppLocalizations l10n, VideoQuality quality) =>
      _single ? _name(quality) : l10n.qualityAtMost(_name(quality));

  static String _name(VideoQuality quality) => switch (quality.label) {
        4320 => '8K',
        2160 => '4K',
        final lines => '${lines}p',
      };

  static String? _size(BuildContext context, int? bytes) {
    if (bytes == null) return null;
    final mb = bytes / (1024 * 1024);
    final number = NumberFormat(
      mb < 10 || mb >= 1024 ? '0.#' : '0',
      Localizations.localeOf(context).languageCode,
    );
    return mb >= 1024
        ? '${number.format(mb / 1024)} GB'
        : '${number.format(mb)} MB';
  }
}
