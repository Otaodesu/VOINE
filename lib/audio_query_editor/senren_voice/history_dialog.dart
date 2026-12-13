import 'package:material_ui/material_ui.dart';

import '../../voicevox_controller.dart';
import '../preview_player/preview_player.dart';
import 'accept_dialog.dart';
import 'senren_voice.dart';

class SenrenHistoryDialog extends StatefulWidget {
  const SenrenHistoryDialog({super.key, required this.history, required this.voicevoxInstance, required this.styleId});

  final List<SenrenHistoryData> history;
  final VoicevoxFlutterController voicevoxInstance;
  final int styleId;

  @override
  State<SenrenHistoryDialog> createState() => _SenrenHistoryDialogState();
}

class _SenrenHistoryDialogState extends State<SenrenHistoryDialog> {
  late final PreviewPlayer _previewPlayer;

  int? _playingIndex;

  // 日時のフォーマット用ヘルパー（intlパッケージがない場合でも動作する簡易版）
  String _formatDateTime(DateTime dt) {
    final y = dt.year;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y/$m/$d $hh:$mm';
  }

  void _preview(int historyIndex) {
    setState(() {
      _playingIndex = historyIndex;
    });
    final targetHistory = widget.history[historyIndex];
    _previewPlayer.play(
      audioQuery: targetHistory.query,
      styleId: widget.styleId,
      startAccentPhraseIndex: 0,
      endAccentPhraseIndex: targetHistory.query.accentPhrases.length - 1,
    );
  }

  void _handlePlayerStateUpdated() {
    if (!mounted) return;
    setState(() {
      _previewPlayer.isPlaying;
      _previewPlayer.isVoicevoxBusy;
    });
  }

  @override
  void initState() {
    super.initState();
    _previewPlayer = PreviewPlayer(
      voicevoxInstance: widget.voicevoxInstance,
      onStateUpdated: _handlePlayerStateUpdated,
      onPreviewStarted: () => {},
    );
  }

  @override
  void dispose() {
    _previewPlayer.dispose;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('調声履歴'),
      contentPadding: const EdgeInsets.fromLTRB(8, 18, 8, 10),
      // 履歴一覧
      content: SizedBox(
        width: double.maxFinite,
        // 履歴が多い場合でも適切な高さでスクロールできるように制限
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
          child: ListView.builder(
            shrinkWrap: true,
            reverse: true, // 最新の履歴を一番下に表示する。チャット画面とそろえた
            itemCount: widget.history.length,
            itemBuilder: (context, index) {
              final eachItem = widget.history[index];

              // switch式とレコードパターンで再生ボタン/停止ボタン/生成中アイコンを切り替える
              final whichShouldShow = switch ((
                index == _playingIndex,
                _previewPlayer.isPlaying,
                _previewPlayer.isVoicevoxBusy,
              )) {
                (true, false, true) => _IconButtonSelectEnum.loadingCircle, // 自アイテム && 停止中 && 生成中
                (true, true, _) => _IconButtonSelectEnum.stopButton, // 自アイテム && 再生中 (生成中かは不問)
                (_, _, _) => _IconButtonSelectEnum.playButton, // それ以外すべて
              };

              return Card(
                margin: .symmetric(vertical: 2, horizontal: 4),
                elevation: 0,
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 14, right: 8),
                  title: Text(eachItem.reason, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Row(
                    children: [
                      Icon(Icons.schedule, size: 13, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(eachItem.time), // item.time が DateTime 型と想定
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),

                  trailing: switch (whichShouldShow) {
                    _IconButtonSelectEnum.playButton => IconButton(
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      tooltip: 'プレビュー再生する',
                      color: theme.colorScheme.outline,
                      onPressed: () => _preview(index),
                    ),

                    _IconButtonSelectEnum.stopButton => IconButton(
                      icon: const Icon(Icons.stop_circle_rounded),
                      tooltip: '停止する',
                      color: theme.colorScheme.outline,
                      onPressed: _previewPlayer.stop,
                    ),

                    _IconButtonSelectEnum.loadingCircle => IconButton(
                      icon: const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: Colors.grey, strokeWidth: 3),
                      ),
                      tooltip: '生成中です',
                      color: theme.colorScheme.outline,
                      onPressed: _previewPlayer.stop,
                    ),
                  },

                  onTap: () async {
                    final result = await showDialog<bool>(
                      context: context,
                      builder: (_) => const RestoreAcceptDialog(),
                    );
                    if (result == true && context.mounted) {
                      Navigator.of(context).pop(eachItem);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('キャンセル'))],
    );
  }
}

enum _IconButtonSelectEnum { playButton, stopButton, loadingCircle }
