import 'dart:async';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../audio_query_type/audio_query_type.dart';
import '../voicevox_controller.dart';
import 'accent_editor/accent_editor.dart';
import 'entrance_snackbar.dart';
import 'length_editor/length_editor.dart';
import 'pitch_editor/pitch_editor.dart';
import 'preview_player/preview_player.dart';
import 'senren_voice/senren_voice.dart';
import 'voice_params_editor/voice_params_editor.dart';
import 'voice_params_editor/voice_params_type.dart';

/// AudioQuery編集UIの外骨格。ModalBottomSheetの中に表示して使う
class AudioQueryEditor extends StatefulWidget {
  const AudioQueryEditor({
    super.key,
    required this.initialPageIndex,
    required this.initialAudioQuery,
    required this.styleId,
    required this.voicevoxInstance,
    required this.onFeedbackWhenDispose,
    required this.onPreviewStarted,
  });

  final EditSheetPageEnum initialPageIndex;
  final AudioQuery initialAudioQuery;
  final int styleId;

  /// 起動済みの[VoicevoxFlutterController]のインスタンスを入れてね
  final VoicevoxFlutterController voicevoxInstance;

  /// プレビュー再生が始まったとき、他の再生を止めてもらうためにコールバックを返す
  final void Function() onPreviewStarted;

  /// 編集UIが閉じられるとき、ダイイングメッセージのように最終的な編集結果を返す。受け取った者には、このAudioQueryを着実に反映させることが求められる。
  final void Function(AudioQuery) onFeedbackWhenDispose;

  @override
  State<AudioQueryEditor> createState() => _AudioQueryEditorState();
}

class _AudioQueryEditorState extends State<AudioQueryEditor> {
  late AudioQuery _audioQuery;
  late EditSheetPageEnum _currentPageIndex;

  late final PreviewPlayer _previewPlayer;
  late final SenrenVoice _senrenVoice; // 調声履歴を管理してもらう

  /// AccentPhrase1個だけプレビュー再生してもらう
  void _previewSinglePhrase(int targetAccentPhraseIndex) {
    _previewPlayer.play(
      audioQuery: _audioQuery,
      styleId: widget.styleId,
      startAccentPhraseIndex: targetAccentPhraseIndex,
      endAccentPhraseIndex: targetAccentPhraseIndex,
    );
  }

  /// AudioQuery全体をプレビュー再生してもらう
  void _previewAll() {
    _previewPlayer.play(
      audioQuery: _audioQuery,
      styleId: widget.styleId,
      startAccentPhraseIndex: 0,
      endAccentPhraseIndex: _audioQuery.accentPhrases.length - 1,
    );
  }

  /// スライダーのonChanged用。見た目を更新するだけ
  void _updateAccentPhrases(List<AccentPhrase> updatedAccentPhrases) {
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: updatedAccentPhrases);
    });
  }

  /// AccentEditor用。アクセント位置の変更や文節の結合/分割をしたときは、pitchとlengthを再生成する必要がある
  Future<void> _updateAccentAndInferPitchAndLength(List<AccentPhrase> updatedAccentPhrases) async {
    // とりあえず見た目を更新する
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: updatedAccentPhrases);
    });

    final regeneratedAccentPhrases = await widget.voicevoxInstance.inferPitchAndLength(
      targetAccentPhrases: updatedAccentPhrases,
      styleId: widget.styleId,
    );
    if (regeneratedAccentPhrases == null) {
      await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
      return;
      // wavキャッシュがあり、vvmが未ダウンロードだとここにたどり着く。vvmのバージョンを上げたときとか。
      // accentは変わっているのにpitchとlengthが変わっていない不整合パターンになる
    }

    // 👻AccentPhrasesが一瞬で取得できる前提になっている
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: regeneratedAccentPhrases);
    });
  }

  /// AccentEditor用。[_updateAccentAndInferPitchAndLength]はasyncなので、プレビュー再生したいときはawaitしてpitchとlengthの再生成を待つ
  Future<void> _inferPitchAndLengthThenPreview({required int previewAccentPhraseIndex}) async {
    await _updateAccentAndInferPitchAndLength(_audioQuery.accentPhrases);
    _previewSinglePhrase(previewAccentPhraseIndex);
  }

  /// AccentEditor用。読みがなを変更したとき、その部分を新しいAccentPhraseで置き換える
  Future<void> _applyKatakanaEdit({required int accentPhraseIndex, required String updatedText}) async {
    // 読み方辞書を通さないほうが使い勝手がいいと思う
    final replacement = await widget.voicevoxInstance.textToAudioQuery(text: updatedText, styleId: widget.styleId);
    if (replacement == null) {
      await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
      return;
    }
    // 👻AudioQueryが一瞬で取得できる前提になっている
    final updatedAccentPhrases = _replaceAccentPhraseWithAudioQuery(
      oldAccentPhrases: _audioQuery.accentPhrases,
      targetAccentPhraseIndex: accentPhraseIndex,
      newAudioQuery: replacement,
    );
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: updatedAccentPhrases);
    });
    // やっぱこれpitchとlengthの再生成するべきでは…？
  }

  /// PitchEditor用。
  Future<void> _resetPitchThenPreview({required int accentPhraseIndex}) async {
    final regeneratedAccentPhrases = await widget.voicevoxInstance.inferPitchAndLength(
      targetAccentPhrases: _audioQuery.accentPhrases,
      styleId: widget.styleId,
    );
    if (regeneratedAccentPhrases == null) {
      await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
      return;
    }
    final updatedAccentPhrases = _resetPitch(
      oldAccentPhrases: _audioQuery.accentPhrases,
      newAccentPhrases: regeneratedAccentPhrases,
      targetAccentPhraseIndex: accentPhraseIndex,
    );
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: updatedAccentPhrases);
    });
    _previewSinglePhrase(accentPhraseIndex);
  }

  /// LengthEditor用。
  Future<void> _resetLengthThenPreview({required int accentPhraseIndex}) async {
    final regeneratedAccentPhrases = await widget.voicevoxInstance.inferPitchAndLength(
      targetAccentPhrases: _audioQuery.accentPhrases,
      styleId: widget.styleId,
    );
    if (regeneratedAccentPhrases == null) {
      await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
      return;
    }
    final updatedAccentPhrases = _resetLength(
      oldAccentPhrases: _audioQuery.accentPhrases,
      newAccentPhrases: regeneratedAccentPhrases,
      targetAccentPhraseIndex: accentPhraseIndex,
    );
    setState(() {
      _audioQuery = _audioQuery.copyWith(accentPhrases: updatedAccentPhrases);
    });
    _previewSinglePhrase(accentPhraseIndex);
  }

  /// VoiceParamsEditor用。
  void _updateVoiceParameters(VoiceParams newParameters) {
    _audioQuery = _audioQuery.copyWith(
      speedScale: newParameters.speedScale,
      pitchScale: newParameters.pitchScale,
      intonationScale: newParameters.intonationScale,
      volumeScale: newParameters.volumeScale,
      prePhonemeLength: newParameters.prePhonemeLength,
      postPhonemeLength: newParameters.postPhonemeLength,
    );

    _previewSinglePhrase(0);
  }

  /// [_previewPlayer]用。
  void _handlePlayerStateUpdated() {
    if (mounted) {
      setState(() {
        _previewPlayer.isVoicevoxBusy;
        _previewPlayer.isPlaying;
      });
    }
  }

  /// [_senrenVoice]用。
  Future<void> _showSenrenHistory() async {
    // _senrenVoice.add(query: _audioQuery, reason: '調声履歴を開いたとき');
    final restoredQuery = await _senrenVoice.showHistoryDialog(
      context: context,
      voicevoxInstance: widget.voicevoxInstance,
      styleId: widget.styleId,
    );
    if (restoredQuery is AudioQuery && mounted) {
      setState(() {
        _audioQuery = restoredQuery;
      });
    }
  }

  /// NavigationBar/NavigationRailのタブ切り替えを反映させる
  void _handleDestinationSelected(int index) {
    setState(() {
      _currentPageIndex = EditSheetPageEnum.fromId(index);
    });
    if (EditSheetPageEnum.fromId(index) == EditSheetPageEnum.closePage) {
      Navigator.pop(context); // 編集UIを閉じる
    }
  }

  @override
  void initState() {
    super.initState();
    _currentPageIndex = widget.initialPageIndex;
    _audioQuery = widget.initialAudioQuery;
    _previewPlayer = PreviewPlayer(
      voicevoxInstance: widget.voicevoxInstance,
      onStateUpdated: _handlePlayerStateUpdated,
      onPreviewStarted: widget.onPreviewStarted,
    );
    _senrenVoice = SenrenVoice();
    _senrenVoice.add(query: _audioQuery, reason: '調声UIを起動したとき');
  }

  @override
  void dispose() {
    super.dispose();
    _previewPlayer.dispose;
    widget.onFeedbackWhenDispose(_audioQuery);
  }

  @override
  Widget build(BuildContext context) {
    /// スマホの横画面のように高さが足りないときは、NavigationBarをNavigationRailに切り替える。単純に横画面を検出するようにしたら、タブレットでは高さが広すぎて違和感があった。
    final shouldBeNavigationRailMode = MediaQuery.of(context).size.height < 600;

    return SizedBox(
      // シート全体の高さをまとめて制御する
      height: shouldBeNavigationRailMode
          ? null // 全画面にする
          : switch (_currentPageIndex) {
              EditSheetPageEnum.accentEditPage => 376 + MediaQuery.of(context).padding.bottom,
              EditSheetPageEnum.intonationEditPage => MediaQuery.of(context).size.height * 0.6,
              EditSheetPageEnum.lengthEditPage => MediaQuery.of(context).size.height * 0.6,
              EditSheetPageEnum.parameterEditPage => MediaQuery.of(context).size.height * 0.7,
              EditSheetPageEnum.closePage => 300,
            },
      child: Row(
        children: [
          // NavigationRailモードのときだけ表示する
          if (shouldBeNavigationRailMode)
            Stack(
              alignment: .topRight,
              children: [
                NavigationRail(
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.show_chart_rounded), label: Text('アクセント')),
                    NavigationRailDestination(icon: Icon(Icons.height_rounded), label: Text('ｲﾝﾄﾈｰｼｮﾝ')),
                    NavigationRailDestination(icon: Icon(Icons.text_rotation_none_rounded), label: Text('長さ')),
                    NavigationRailDestination(icon: Icon(Icons.tune_rounded), label: Text('話速など')),
                    NavigationRailDestination(icon: Icon(Icons.close_rounded), label: Text('閉じる')),
                  ],
                  selectedIndex: _currentPageIndex.id,
                  onDestinationSelected: _handleDestinationSelected,
                  groupAlignment: 0.2, // 本当はNavBarと同様にアイコンを等間隔に配置したい。
                  labelType: NavigationRailLabelType.all,
                ),
                if (_previewPlayer.isVoicevoxBusy)
                  RotatedBox(quarterTurns: -1, child: LinearProgressIndicator(minHeight: 2)),
              ],
            ),

          // NavigationRailとエディター本体とが領域を取り合うので優先順位をつけるためにいる
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(width: 8),
                    _previewPlayer.isPlaying
                        ? IconButton(
                            tooltip: '再生を停止する',
                            color: Colors.black45,
                            icon: Icon(Icons.stop_rounded),
                            onPressed: () => _previewPlayer.stop(),
                          )
                        : IconButton(
                            tooltip: '先頭からストリーミング再生する',
                            color: Colors.black45,
                            icon: Icon(Icons.play_arrow_rounded),
                            onPressed: () {
                              _previewAll();
                              _senrenVoice.add(query: _audioQuery, reason: '先頭から再生開始したとき');
                            },
                          ),
                    Expanded(child: SizedBox()),
                    IconButton(
                      tooltip: '調声履歴を表示する',
                      color: Colors.black45,
                      icon: Icon(Icons.history_rounded),
                      onPressed: _showSenrenHistory,
                    ),
                    IconButton(
                      tooltip: '調声履歴に追加する',
                      color: Colors.black45,
                      icon: Icon(Icons.bookmark_border_rounded),
                      onPressed: () {
                        _senrenVoice.add(query: _audioQuery, reason: '保存ボタンをタップしたとき');
                        Fluttertoast.showToast(msg: '調声履歴に追加しました');
                      },
                    ),
                    SizedBox(width: 8),
                  ],
                ),

                // NavigationBarとエディター本体とが領域を取り合うので優先順位をつけるためにいる
                Expanded(
                  // enumに連動してページを切り替える
                  child: switch (_currentPageIndex) {
                    EditSheetPageEnum.accentEditPage => AccentEditor(
                      accentPhrases: _audioQuery.accentPhrases,
                      pleaseUpdateThenInferPitchAndLength: _updateAccentAndInferPitchAndLength,
                      pleaseApplyKatakanaEdit: _applyKatakanaEdit,
                      pleaseInferPitchAndLengthThenPreview: _inferPitchAndLengthThenPreview,
                    ),

                    EditSheetPageEnum.intonationEditPage => PitchEditor(
                      accentPhrases: _audioQuery.accentPhrases,
                      pleaseUpdatePitch: _updateAccentPhrases,
                      onPitchChangeEnd: _previewSinglePhrase,
                      pleaseResetThisPitch: _resetPitchThenPreview,
                    ),

                    EditSheetPageEnum.lengthEditPage => LengthEditor(
                      accentPhrases: _audioQuery.accentPhrases,
                      pleaseUpdateLength: _updateAccentPhrases,
                      onLengthChangeEnd: _previewSinglePhrase,
                      pleaseResetThisLength: _resetLengthThenPreview,
                    ),

                    EditSheetPageEnum.parameterEditPage => VoiceParamsEditor(
                      initialParameters: VoiceParams(
                        speedScale: _audioQuery.speedScale,
                        pitchScale: _audioQuery.pitchScale,
                        intonationScale: _audioQuery.intonationScale,
                        volumeScale: _audioQuery.volumeScale,
                        prePhonemeLength: _audioQuery.prePhonemeLength,
                        postPhonemeLength: _audioQuery.postPhonemeLength,
                      ),
                      onParametersChanged: _updateVoiceParameters,
                    ),

                    EditSheetPageEnum.closePage => const SizedBox.shrink(),
                  },
                ),

                if (!shouldBeNavigationRailMode)
                  Stack(
                    // 重ねる。childrenリストの[0]が一番下のレイヤー。単純にColumnで並べるとNavigationBarが太く見えるため。
                    children: [
                      NavigationBar(
                        destinations: const [
                          NavigationDestination(icon: Icon(Icons.show_chart_rounded), label: 'アクセント'),
                          NavigationDestination(icon: Icon(Icons.height_rounded), label: 'ｲﾝﾄﾈｰｼｮﾝ'),
                          NavigationDestination(icon: Icon(Icons.text_rotation_none_rounded), label: '長さ'),
                          NavigationDestination(icon: Icon(Icons.tune_rounded), label: '話速など'),
                          NavigationDestination(icon: Icon(Icons.close_rounded), label: '閉じる'),
                        ],
                        selectedIndex: _currentPageIndex.id,
                        onDestinationSelected: _handleDestinationSelected,
                      ),

                      if (_previewPlayer.isVoicevoxBusy) LinearProgressIndicator(minHeight: 2),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

List<AccentPhrase> _replaceAccentPhraseWithAudioQuery({
  required List<AccentPhrase> oldAccentPhrases,
  required int targetAccentPhraseIndex,
  required AudioQuery newAudioQuery,
}) {
  final updatedAccentPhrases = <AccentPhrase>[];

  for (var i = 0; i < oldAccentPhrases.length; i++) {
    if (i == targetAccentPhraseIndex) {
      for (final pickedAccentPhrase in newAudioQuery.accentPhrases) {
        updatedAccentPhrases.add(pickedAccentPhrase);
      }
    } else {
      updatedAccentPhrases.add(oldAccentPhrases[i]);
    }
  }

  return updatedAccentPhrases;
}

/// Lengthを再生成した [newAccentPhrases] でリセットする
List<AccentPhrase> _resetLength({
  required List<AccentPhrase> oldAccentPhrases,
  required List<AccentPhrase> newAccentPhrases,
  required int targetAccentPhraseIndex,
}) {
  if (targetAccentPhraseIndex < 0 ||
      targetAccentPhraseIndex >= oldAccentPhrases.length ||
      oldAccentPhrases.length != newAccentPhrases.length) {
    Fluttertoast.showToast(msg: 'そんなはずはない');
    return oldAccentPhrases;
  }

  final oldPhrase = oldAccentPhrases[targetAccentPhraseIndex];
  final newPhrase = newAccentPhrases[targetAccentPhraseIndex];

  if (oldPhrase.moras.length != newPhrase.moras.length) {
    Fluttertoast.showToast(msg: 'そんなはずはない');
    return oldAccentPhrases;
  }

  // morasリストの中にある各Moraのlength(consonantLength, vowelLength)を新しいものに置き換える
  final updatedMoras = List<Mora>.generate(oldPhrase.moras.length, (i) {
    final oldMora = oldPhrase.moras[i];
    final newMora = newPhrase.moras[i];

    // freezedのcopyWithを使って、lengthパラメータのみnewMoraの値で上書きする
    return oldMora.copyWith(consonantLength: newMora.consonantLength, vowelLength: newMora.vowelLength);
  });

  // pauseMoraが存在する場合は、同様にlengthパラメータを置き換える
  Mora? updatedPauseMora;
  if (oldPhrase.pauseMora != null && newPhrase.pauseMora != null) {
    updatedPauseMora = oldPhrase.pauseMora!.copyWith(
      consonantLength: newPhrase.pauseMora!.consonantLength,
      vowelLength: newPhrase.pauseMora!.vowelLength,
    );
  }

  // 更新したmorasとpauseMoraを持つ新しいAccentPhraseを生成する
  final updatedPhrase = oldPhrase.copyWith(moras: updatedMoras, pauseMora: updatedPauseMora);

  // 古いリストをベースにして新しいリストを作成し、対象インデックスの要素を上書きする
  final resultPhrases = List<AccentPhrase>.from(oldAccentPhrases);
  resultPhrases[targetAccentPhraseIndex] = updatedPhrase;

  return resultPhrases;
}

/// Pitchを再生成した [newAccentPhrases] でリセットする
List<AccentPhrase> _resetPitch({
  required List<AccentPhrase> oldAccentPhrases,
  required List<AccentPhrase> newAccentPhrases,
  required int targetAccentPhraseIndex,
}) {
  if (targetAccentPhraseIndex < 0 ||
      targetAccentPhraseIndex >= oldAccentPhrases.length ||
      oldAccentPhrases.length != newAccentPhrases.length) {
    Fluttertoast.showToast(msg: 'そんなはずはない');
    return oldAccentPhrases;
  }

  final oldPhrase = oldAccentPhrases[targetAccentPhraseIndex];
  final newPhrase = newAccentPhrases[targetAccentPhraseIndex];

  if (oldPhrase.moras.length != newPhrase.moras.length) {
    Fluttertoast.showToast(msg: 'そんなはずはない');
    return oldAccentPhrases;
  }

  // morasリストの中にある各Moraのpitchを新しいものに置き換える
  final updatedMoras = List<Mora>.generate(oldPhrase.moras.length, (i) {
    final oldMora = oldPhrase.moras[i];
    final newMora = newPhrase.moras[i];

    // freezedのcopyWithを使って、pitchパラメータのみnewMoraの値で上書きする
    // oldMora.copyWith(consonantLength: newMora.consonantLength, vowelLength: newMora.vowelLength);
    return oldMora.copyWith(pitch: newMora.pitch);
  });

  // 更新したmorasを持つ新しいAccentPhraseを生成する
  final updatedPhrase = oldPhrase.copyWith(moras: updatedMoras);

  // 古いリストをベースにして新しいリストを作成し、対象インデックスの要素を上書きする
  final resultPhrases = List<AccentPhrase>.from(oldAccentPhrases);
  resultPhrases[targetAccentPhraseIndex] = updatedPhrase;

  return resultPhrases;
}
