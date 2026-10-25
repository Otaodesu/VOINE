import 'package:shared_preferences/shared_preferences.dart';

/// ストリーミング音声合成のチャンクサイズを保存する
void saveChunkDurationSetting(Duration chunkDuration) async {
  final prefsInstance = await SharedPreferences.getInstance();
  await prefsInstance.setInt('chunk_duration_in_milliseconds', chunkDuration.inMilliseconds); // キー名の変更時は要注意☘.
  print('${DateTime.now()}😆${chunkDuration.inMilliseconds}msを保存したでな');
}

/// ストリーミング音声合成のチャンクサイズを読み込む。保存していなければデフォルトの値を返す。
Future<Duration> loadChunkDurationSetting() async {
  final prefsInstance = await SharedPreferences.getInstance();
  final inMilliseconds = prefsInstance.getInt('chunk_duration_in_milliseconds'); // キー名の変更時は要注意☘
  if (inMilliseconds != null) {
    return Duration(milliseconds: inMilliseconds);
  } else {
    return Duration(milliseconds: 800); // とりま: 800msならミドルスペックのSoC(Dimensity 7300)でも動いた
  }
}
