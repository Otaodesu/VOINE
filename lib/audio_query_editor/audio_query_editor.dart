import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../audio_query_type/audio_query_type.dart';
import '../voicevox_controller.dart';
import 'accent_editor/accent_editor.dart';
import 'entrance_snackbar.dart';
import 'length_editor/length_editor.dart';
import 'pitch_editor/pitch_editor.dart';
import 'preview_player/preview_player.dart';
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

  /// プレビューを再生してもらう
  void _preview(int targetAccentPhraseIndex) {
    _previewPlayer.requestPlay(audioQuery: _audioQuery, targetAccentPhraseIndex: targetAccentPhraseIndex);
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
    _previewPlayer.requestPlay(audioQuery: _audioQuery, targetAccentPhraseIndex: previewAccentPhraseIndex);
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

    _previewPlayer.requestPlay(audioQuery: _audioQuery, targetAccentPhraseIndex: 0); // サンプルを鳴らす
  }

  /// [_previewPlayer]用。
  void _handleBusyOrFreeUpdated() {
    if (mounted) {
      setState(() {
        _previewPlayer.isVoicevoxBusy;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _currentPageIndex = widget.initialPageIndex;
    _audioQuery = widget.initialAudioQuery;
    _previewPlayer = PreviewPlayer(
      styleId: widget.styleId,
      voicevoxInstance: widget.voicevoxInstance,
      onBusyOrFreeUpdated: _handleBusyOrFreeUpdated,
      onPreviewStarted: widget.onPreviewStarted,
    );
  }

  @override
  void dispose() {
    super.dispose();
    widget.onFeedbackWhenDispose(_audioQuery);
  }

  @override
  Widget build(BuildContext context) {
    /// スマホの横画面のように、高さが足りないときはNavigationBarをNavigationRailに切り替える。単純に横画面で切り替えると、タブレットだと高さが広すぎて違和感があった。
    final shouldBeNavigationRailMode = MediaQuery.of(context).size.height < 600;

    return SizedBox(
      // シート全体の高さをまとめて制御する
      height: shouldBeNavigationRailMode
          ? null // 全画面になる
          : switch (_currentPageIndex) {
              EditSheetPageEnum.accentEditPage => 376 + MediaQuery.of(context).padding.bottom,
              EditSheetPageEnum.intonationEditPage => MediaQuery.of(context).size.height * 0.6,
              EditSheetPageEnum.lengthEditPage => MediaQuery.of(context).size.height * 0.5,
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
                  groupAlignment: 0.2, // 本当はNavBarと同様にアイコンを等間隔に配置したい。
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: _currentPageIndex.id,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.show_chart_rounded), label: Text('アクセント')),
                    NavigationRailDestination(icon: Icon(Icons.height_rounded), label: Text('ｲﾝﾄﾈｰｼｮﾝ')),
                    NavigationRailDestination(icon: Icon(Icons.text_rotation_none_rounded), label: Text('長さ')),
                    NavigationRailDestination(icon: Icon(Icons.tune_rounded), label: Text('話速など')),
                    NavigationRailDestination(icon: Icon(Icons.close_rounded), label: Text('閉じる')),
                  ],
                  onDestinationSelected: (int index) {
                    setState(() {
                      _currentPageIndex = EditSheetPageEnum.fromId(index);
                    });
                    if (EditSheetPageEnum.fromId(index) == EditSheetPageEnum.closePage) {
                      Navigator.pop(context); // 編集UIを閉じる
                    }
                  },
                ),
                if (_previewPlayer.isVoicevoxBusy)
                  RotatedBox(quarterTurns: -1, child: LinearProgressIndicator(minHeight: 2)),
              ],
            ),

          // NavigationRailとエディター本体とが領域を取り合うので優先順位をつけるためにいる
          Expanded(
            child: Column(
              children: [
                // NavigationBarとエディター本体とが領域を取り合うので優先順位をつけるためにいる
                Expanded(
                  // enumに連動してページを切り替える
                  child: switch (_currentPageIndex) {
                    EditSheetPageEnum.accentEditPage => Column(
                      mainAxisAlignment: .center,
                      children: [
                        const SizedBox(height: 48),
                        AccentEditor(
                          accentPhrases: _audioQuery.accentPhrases,
                          pleaseUpdateThenInferPitchAndLength: _updateAccentAndInferPitchAndLength,
                          pleaseApplyKatakanaEdit: _applyKatakanaEdit,
                          pleaseInferPitchAndLengthThenPreview: _inferPitchAndLengthThenPreview,
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),

                    EditSheetPageEnum.intonationEditPage => PitchEditor(
                      accentPhrases: _audioQuery.accentPhrases,
                      pleaseUpdatePitch: _updateAccentPhrases,
                      onPitchChangeEnd: _preview,
                    ),

                    EditSheetPageEnum.lengthEditPage => LengthEditor(
                      accentPhrases: _audioQuery.accentPhrases,
                      onChanged: _updateAccentPhrases,
                      onLengthChangeEnd: _preview,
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
                    // 重ねる。childrenリストの[0]が一番下のレイヤー
                    children: [
                      NavigationBar(
                        onDestinationSelected: (int index) {
                          setState(() {
                            _currentPageIndex = EditSheetPageEnum.fromId(index);
                          });
                          if (EditSheetPageEnum.fromId(index) == EditSheetPageEnum.closePage) {
                            Navigator.pop(context); // 編集UIを閉じる
                          }
                        },
                        selectedIndex: _currentPageIndex.id,
                        destinations: const [
                          NavigationDestination(icon: Icon(Icons.show_chart_rounded), label: 'アクセント'),
                          NavigationDestination(icon: Icon(Icons.height_rounded), label: 'ｲﾝﾄﾈｰｼｮﾝ'),
                          NavigationDestination(icon: Icon(Icons.text_rotation_none_rounded), label: '長さ'),
                          NavigationDestination(icon: Icon(Icons.tune_rounded), label: '話速など'),
                          NavigationDestination(icon: Icon(Icons.close_rounded), label: '閉じる'),
                        ],
                      ),

                      if (_previewPlayer.isVoicevoxBusy) LinearProgressIndicator(minHeight: 2),
                      // ↑単純にColumnに挟み込むと縦スクロールのparams_editorと相性が悪そうだとか思ったため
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
  required final List<AccentPhrase> oldAccentPhrases,
  required final int targetAccentPhraseIndex,
  required final AudioQuery newAudioQuery,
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
