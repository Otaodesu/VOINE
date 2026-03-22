import '../../audio_query_type/audio_query_type.dart';

/// AccentPhraseを指定したモーラIndexで2つに分割する。[0, 1, 2, 3]で2を指定すると[0, 1, 2][3]になる。
/// できるだけ本家の挙動をパクりたい…！
List<AccentPhrase> splitRightMora({
  required final List<AccentPhrase> accentPhrases,
  required final int targetAccentPhraseIndex,
  required final int targetMoraIndex,
}) {
  final targetAccentPhrase = accentPhrases[targetAccentPhraseIndex];

  // まずはモーラのリストを左右の2つに分割する
  final List<Mora> leftMoras = [];
  final List<Mora> rightMoras = [];

  for (int i = 0; i < targetAccentPhrase.moras.length; i++) {
    if (i <= targetMoraIndex) {
      leftMoras.add(targetAccentPhrase.moras[i]);
    } else {
      rightMoras.add(targetAccentPhrase.moras[i]);
    }
  }

  print(leftMoras);
  print(rightMoras);

  // AccentPhrase.morasは空ではいけない。きびしい世界。
  if (leftMoras.isEmpty || rightMoras.isEmpty) {
    throw Exception('😫なんかおかしいってこれ！！');
  }

  // accentの最小値は1だよ！つまりleftAccentはleftMoras.lengthを超えてはいけないよ！
  late final int leftAccent;
  if (leftMoras.length >= targetAccentPhrase.accent) {
    leftAccent = targetAccentPhrase.accent;
  } else {
    leftAccent = leftMoras.length; // 不運にも超えていたら最後のモーラをアクセントに抜擢する
  }

  final leftAccentPhrase = AccentPhrase(
    moras: leftMoras,
    accent: leftAccent,
    pauseMora: null, // nullでええんちゃう？
    isInterrogative: false, // 文末以外に？がつくことはないでしょ！
  );

  // 今度は右側。[0, 1, 2][3, 4, 5, 6]で、もとのaccentが5ならrightAccentは2にする。
  late final int rightAccent;
  if (rightMoras.length > targetAccentPhrase.moras.length - targetAccentPhrase.accent) {
    rightAccent = rightMoras.length + targetAccentPhrase.accent - targetAccentPhrase.moras.length;
  } else {
    rightAccent = 1; // 不運にも超えていたら最初のモーラをアクセントに抜擢する
  }

  final rightAccentPhrase = AccentPhrase(
    moras: rightMoras,
    accent: rightAccent,
    pauseMora: targetAccentPhrase.pauseMora,
    isInterrogative: targetAccentPhrase.isInterrogative,
  );

  // 最終的な組み立て作業をする
  final List<AccentPhrase> updatedAccentPhrases = [];

  for (int i = 0; i < accentPhrases.length; i++) {
    if (i == targetAccentPhraseIndex) {
      updatedAccentPhrases.add(leftAccentPhrase);
      updatedAccentPhrases.add(rightAccentPhrase);
    } else {
      updatedAccentPhrases.add(accentPhrases[i]);
    }
  }

  return updatedAccentPhrases;
}
