import 'package:material_ui/material_ui.dart';

import '../../audio_query_type/audio_query_type.dart';
import '../../voicevox_controller.dart';
import 'history_dialog.dart';

/// 調声履歴を保存し復元できるようにする。Undo/Redoのかわりに作った
/// いまのところAudioQueryEditorを閉じるごとにリセットする
class SenrenVoice {
  SenrenVoice();

  /// messagesと同様に[0]が最新！
  final List<SenrenHistoryData> _history = [];

  /// 調声履歴に追加する。[reason]はとりあえず「～したとき」で揃えてみること。
  void add({required AudioQuery query, required String reason}) {
    _history.insert(0, SenrenHistoryData(query: query, reason: reason, time: DateTime.now()));
  }

  /// 調声履歴を表示する。復元を選択した場合はそのAudioQueryを返す。
  Future<AudioQuery?> showHistoryDialog({
    required BuildContext context,
    required VoicevoxFlutterController voicevoxInstance,
    required int styleId,
  }) async {
    final result = await showDialog<SenrenHistoryData>(
      context: context,
      builder: (BuildContext context) {
        return SenrenHistoryDialog(history: _history, voicevoxInstance: voicevoxInstance, styleId: styleId);
      },
    );

    if (result == null) {
      return null;
    } else {
      return result.query;
    }
  }
}

class SenrenHistoryData {
  const SenrenHistoryData({required this.query, required this.reason, required this.time});

  final AudioQuery query;
  final String reason;
  final DateTime time;
}
