import 'package:flutter/material.dart';

import '../message_synthesizer/chunk_duration_preference.dart';

/// チャンクサイズの設定を変更できるカード
class ChunkDurationCard extends StatefulWidget {
  const ChunkDurationCard({super.key});

  @override
  State<ChunkDurationCard> createState() => _ChunkDurationCardState();
}

class _ChunkDurationCardState extends State<ChunkDurationCard> {
  int _chunkMilliseconds = 300;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ストリーミング音声合成のチャンクサイズ', style: TextStyle(fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$_chunkMilliseconds ms',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              min: 100,
              max: 5000,
              divisions: 49, // 100ms刻み
              value: _chunkMilliseconds.toDouble(),
              onChanged: (value) {
                setState(() {
                  _chunkMilliseconds = value.round();
                });
              },
              onChangeEnd: (value) {
                _saveChunkDuration(value.round());
              },
            ),
            Text(
              '音声が途切れる場合は、チャンクサイズを大きくしてください。\nただし、発話開始までの時間が長くなります。',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
