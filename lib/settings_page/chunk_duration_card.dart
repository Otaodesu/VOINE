import 'package:material_ui/material_ui.dart';

import '../message_synthesizer/chunk_duration_preference.dart';

/// メモ
/// ストリーミング音声合成をオフにするには、チャンクサイズに極端に大きな値(1時間)を設定します。
/// loadChunkDurationSetting()で読み出したDurationがどのような値でも対応できるようにする必要があります。
/// デフォルトのチャンクサイズは800msです。

/// チャンクサイズの設定を変更できるカード
class ChunkDurationCard extends StatefulWidget {
  const ChunkDurationCard({super.key});

  @override
  State<ChunkDurationCard> createState() => _ChunkDurationCardState();
}

class _ChunkDurationCardState extends State<ChunkDurationCard> {
  static const int _defaultChunkMs = 800;
  static const int _minChunkMs = 400;
  static const int _maxChunkMs = 2000;
  static const int _offDurationMs = 3600000; // 1時間 (オフ扱い)

  int _chunkMilliseconds = _defaultChunkMs;

  bool get _isStreamingEnabled => _chunkMilliseconds <= _maxChunkMs;

  void _saveChunkDuration(int chunkMilliseconds) {
    saveChunkDurationSetting(Duration(milliseconds: chunkMilliseconds));
  }

  Future<void> _initialize() async {
    final chunkDuration = await loadChunkDurationSetting();
    setState(() {
      _chunkMilliseconds = chunkDuration.inMilliseconds;
    });
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ストリーミング音声合成 オン/オフ スイッチ
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ストリーミング音声合成', style: TextStyle(fontWeight: FontWeight.bold)),
              value: _isStreamingEnabled,
              onChanged: (bool enabled) {
                final newMs = enabled ? _defaultChunkMs : _offDurationMs;
                setState(() => _chunkMilliseconds = newMs);
                _saveChunkDuration(newMs);
              },
              subtitle: Text('発話開始までの待ち時間を大幅に短縮します。', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ),

            if (_isStreamingEnabled) ...[
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('チャンクサイズ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$_chunkMilliseconds ms',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimary),
                    ),
                  ),
                ],
              ),
              Slider(
                min: _minChunkMs.toDouble(),
                max: _maxChunkMs.toDouble(),
                divisions: (_maxChunkMs - _minChunkMs) ~/ 200, // 200ms刻み (9分割)
                value: _chunkMilliseconds.clamp(_minChunkMs, _maxChunkMs).toDouble(),
                onChanged: (value) => setState(() => _chunkMilliseconds = value.round()),
                onChangeEnd: (value) => _saveChunkDuration(value.round()),
              ),
              Text(
                'チャンクサイズを小さくすると待ち時間が短縮されます。\n音声が途切れる場合はチャンクサイズを大きくしてください。',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
