import 'voicevox_characters.dart';

// 🐎アプリ全体からアクセスするfinalのグローバル変数をここに書く予定。

/// 初めてアクセスした瞬間に中身が組み立てられる。ウソやろこんなことをしていいのか…！
/// [voicevoxCharacters]を動作中に書き換えるように変更したらバグりそう。
final Map<int, String> styleIdToVvmNameMap = {
  for (final character in voicevoxCharacters)
    for (final style in character.styles) style.styleId: style.vvmName,
};
