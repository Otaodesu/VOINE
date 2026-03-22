import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:voicevox_flutter/voicevox_flutter.dart';

import 'audio_query_type/audio_query_type.dart';
import 'const/vvm_location.dart';

// パッケージから assets/ にアクセスできないことが判明したのでここでファイルを操作することにした
class VoicevoxFlutterController {
  late final VoicevoxFlutter _voicevoxFlutter;

  // オリチャー: モデルが必要になってからメモリ上に展開する
  final List<String> _loadedModelNames = []; // "0.vvm" とか

  /// late変数の初期化が完了するまでは足止めしなければならない。Completerを使って通知してみる。アプリ起動後自動で音声合成し始めるのでここにもいる！
  final _initializationCompleter = Completer();

  /// 同じモデルを二重に読み込ませるとクラッシュするため、[_prepareModel]が二重に動作しないようにしなければならない。アクセント編集スライダーの搭載によって[inferPitchAndLength]が連打されることで、これが実際に起こってしまった！
  bool _isModelLoading = false;

  /// voicevox_flutterを起動する
  Future<void> initialize() async {
    _voicevoxFlutter = VoicevoxFlutter();

    // アセットからアプリケーションディレクトリに`open_jtalk_dict`をコピーする
    final openJTalkDictDir = Directory('${(await getApplicationSupportDirectory()).path}/open_jtalk_dic_utf_8-1.11');
    if (!openJTalkDictDir.existsSync()) {
      openJTalkDictDir.createSync();
      final openJTalkDictAssetDir = Directory('assets/open_jtalk_dic_utf_8-1.11');

      final AssetManifest assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final List<String> assets = assetManifest.listAssets();
      // open_jtalk_dic_utf_8-1.11ディレクトリ以下のファイルをコピーする。forEachではawaitできてない疑惑があったためfor-inの素直な記述に改めた
      final openJTalkAssets = assets.where((e) => e.contains(openJTalkDictAssetDir.path)).toList();
      for (final path in openJTalkAssets) {
        await _copyFile(fileName: p.basename(path), from: openJTalkDictAssetDir, to: openJTalkDictDir);
      }
    }
    await _voicevoxFlutter.initialize(openJTalkDictDir: openJTalkDictDir);

    _initializationCompleter.complete(); // しっかり報告する🫡
  }

  /// テキストから AudioQuery を生成する。モデルが未ダウンロードならnullを返す。
  Future<AudioQuery?> textToAudioQuery({required String text, required int styleId}) async {
    await _initializationCompleter.future; // 起動が完了するまで待つ
    final loadResult = await _prepareModel(styleId: styleId);
    if (!loadResult) {
      return null;
    }
    final output = await _voicevoxFlutter.textToAudioQuery(text: text, styleId: styleId);
    final Map<String, dynamic> audioQueryDynamic = jsonDecode(output);

    return AudioQuery.fromJson(audioQueryDynamic);
  }

  /// AudioQuery から音声合成する
  Future<File?> audioQueryToWav({required AudioQuery audioQuery, required int styleId}) async {
    await _initializationCompleter.future;
    final loadResult = await _prepareModel(styleId: styleId);
    if (!loadResult) {
      return null;
    }
    final encodedJson = jsonEncode(audioQuery.toJson());
    final wavFile = await _navigateWavCache(audioQuery);
    await _voicevoxFlutter.audioQueryToWav(audioQuery: encodedJson, styleId: styleId, output: wavFile);
    return wavFile;
  }

  /// AccentPhrasesのpitchとlengthをaccentに合わせて再生成する。
  Future<List<AccentPhrase>?> inferPitchAndLength({
    required List<AccentPhrase> targetAccentPhrases,
    required int styleId,
  }) async {
    await _initializationCompleter.future;
    final loadResult = await _prepareModel(styleId: styleId);
    if (!loadResult) {
      return null;
    }

    final jsonString = jsonEncode(targetAccentPhrases);
    final asString = await _voicevoxFlutter.inferPitchAndLength(accentPhrases: jsonString, styleId: styleId);

    final List<dynamic> asDynamicList = jsonDecode(asString);

    final regeneratedAccentPhrases = <AccentPhrase>[];
    for (final picked in asDynamicList) {
      final regeneratedAccentPhrase = AccentPhrase.fromJson(picked);
      regeneratedAccentPhrases.add(regeneratedAccentPhrase);
    }
    return regeneratedAccentPhrases;
  }

  // 必要なVVMモデルを探してロードする関数。モデルが必要になる前に実行すること。モデルが未ダウンロードのときにfalseを返すのでうまく対処すること。
  Future<bool> _prepareModel({required int styleId}) async {
    await _initializationCompleter.future; // 呼び出し元と二重になる説あるが一応置いとく

    final requiredModelFile = await navigateVvmFile(styleId);

    if (requiredModelFile == null) {
      throw Exception('😫このstyleId: $styleIdに対応するVVMモデルがどれなのかわかりません');
    }

    if (!await requiredModelFile.exists()) {
      debugPrint('😿VVMモデル${requiredModelFile.path}はまだダウンロードされていないようです…');
      return false;
    }

    while (_isModelLoading) {
      print('😴モデルの読み込み中っぽいのでちょっと待ちます！');
      await Future.delayed(Duration(milliseconds: 100));
    }

    if (_loadedModelNames.contains(p.basename(requiredModelFile.path))) {
      return true;
    }

    debugPrint('${DateTime.now()}😸VVMモデル$requiredModelFileが必要になったので読み込みます');

    _isModelLoading = true; // 👻
    await _voicevoxFlutter.loadVoiceModel(modelFile: requiredModelFile); // ↕️モデル読み込みの時間経過あり
    _isModelLoading = false; // 👻

    debugPrint('${DateTime.now()}😹VVMモデル${requiredModelFile.path}を読み込みました');

    _loadedModelNames.add(p.basename(requiredModelFile.path));
    return true;
  }

  void dispose() {
    _voicevoxFlutter.dispose();
  }
}

/// AudioQueryに対応するキャッシュ済みWAVファイルを取得する。見つからなければnullを返す。
Future<File?> tryToFindWavCache(AudioQuery audioQuery) async {
  final cache = await _navigateWavCache(audioQuery);

  if (await cache.exists()) {
    return cache;
  } else {
    return null;
  }

  /// [_navigateWavCache]をグローバル関数にしてもいいけどどうせキャッシュが存在するか確認するからこうしてみた
}

/// AudioQueryに対応するWAVの保存先を案内する。
Future<File> _navigateWavCache(AudioQuery audioQuery) async {
  final jsonString = jsonEncode(audioQuery.toJson());
  final bytes = utf8.encode(jsonString);
  final digest = md5.convert(bytes);
  final hash = digest.toString();
  final cacheLocation = File('${(await getTemporaryDirectory()).path}/$hash.wav');

  return cacheLocation;
}

/// 指定されたファイル（assets/を想定）をコピーする
Future<void> _copyFile({required String fileName, required Directory from, required Directory to}) async {
  // とりあえずStringは曖昧かなと思って手を出してみたもののなんも変わってない気がする
  final data = await rootBundle.load('${from.path}/$fileName'); // 別isolateの中でrootBundleは動かんらしい
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  await File('${to.path}/$fileName').writeAsBytes(bytes);
}
