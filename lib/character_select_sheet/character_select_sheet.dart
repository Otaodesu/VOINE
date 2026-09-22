import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:path/path.dart' as path;

import '../const/final.dart';
import '../const/voicevox_characters.dart';
import '../const/vvm_location.dart';
import '../vvm_downloader/confirmation_dialog.dart';
import 'favorability_gauge.dart';
import 'style_long_press_dialog.dart';
import 'user_icon.dart';

/// 話者を選択するリストのウィジェット。拡張性を高めるためにmainから分離した
class CharacterSelectSheet extends StatefulWidget {
  const CharacterSelectSheet({
    super.key,
    required this.onAttachPhotoPressed,
    required this.onAttachFilePressed,
    required this.onCharacterPressed,
  });

  final VoidCallback onAttachPhotoPressed;
  final VoidCallback onAttachFilePressed;
  final void Function(types.User) onCharacterPressed;

  @override
  State<CharacterSelectSheet> createState() => _CharacterSelectSheetState();
}

class _CharacterSelectSheetState extends State<CharacterSelectSheet> {
  Map<int, int> _speakerIdUseCountMap = {};
  List<String> _downloadedModelNames = [];
  Map<int, String> _userIconMap = {};

  Future<void> _handleCharacterNamePressed({required VoicevoxCharacter character, required VoiceStyle style}) async {
    if (_isHerModelDownloaded(styleId: style.styleId)) {
      final user = types.User(
        id: character.characterId, // (UUID)
        firstName: character.name, // ずんだもん
        lastName: style.name, // ノーマル
        imageUrl: _userIconMap[style.styleId], // カスタムアイコンのパス
        updatedAt: style.styleId, // 3 特大の禍根👺: ここにstyleID!?!?
      );

      Navigator.pop(context);
      widget.onCharacterPressed(user);
      incrementSpeakerUseCount(
        speakerId: user.updatedAt ?? -1, // 禍根: ID-1の使用履歴が増えるかも.
      );
    } else {
      // ダウンロードするためのダイアログを表示する
      await showDialog(
        context: context,
        builder: (BuildContext context) {
          return DownloadConfirmationDialog(styleId: style.styleId);
        },
      );
      await _initialize();
    }
  }

  void _handleCharacterNameLongPressed({required VoicevoxCharacter character, required VoiceStyle style}) async {
    await showVoiceStyleLongPressDialog(
      character: character,
      style: style,
      context: context,
      onSetUserIconPressed: () async {
        await pickAndRegisterUserIcon(style.styleId);
        await _initialize();
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _speakerIdUseCountMap = await loadSpeakerIdUseCountMap();
    _downloadedModelNames = await _getDownloadedModelNames();
    _userIconMap = await loadUserIconMap();

    setState(() {
      _downloadedModelNames;
    });
  }

  bool _isHerModelDownloaded({required int? styleId}) {
    final herModelName = styleIdToVvmNameMap[styleId];
    if (_downloadedModelNames.contains(herModelName)) {
      return true;
    } else {
      return false;
    }
  }

  List<Widget> _prepareTextButtons(BuildContext context) {
    final flatList = <Widget>[];

    for (final eachCharacter in voicevoxCharacters) {
      for (final eachStyle in eachCharacter.styles) {
        final iconPath = _userIconMap[eachStyle.styleId];
        flatList.add(
          TextButton(
            onPressed: () => _handleCharacterNamePressed(character: eachCharacter, style: eachStyle),
            onLongPress: () => _handleCharacterNameLongPressed(character: eachCharacter, style: eachStyle),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  backgroundImage: iconPath == null ? null : FileImage(File(iconPath)),
                  child: iconPath == null ? const Icon(Icons.person_rounded, color: Colors.black12) : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '${eachCharacter.name}（${eachStyle.name}）', // ずんだもん（ノーマル）
                    style: TextStyle(
                      color: _isHerModelDownloaded(styleId: eachStyle.styleId)
                          ? null
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                SpeakerFavorabilityGauge(speakerUseCount: _speakerIdUseCountMap[eachStyle.styleId] ?? 0),
              ],
            ),
          ),
        );
      }
    }

    flatList.add(
      TextButton(
        onPressed: () {
          Navigator.pop(context);
          widget.onAttachPhotoPressed();
        },
        child: const Align(alignment: AlignmentDirectional.centerStart, child: Text('Photo')),
      ),
    );

    flatList.add(
      TextButton(
        onPressed: () {
          Navigator.pop(context);
          widget.onAttachFilePressed();
        },
        child: const Align(alignment: AlignmentDirectional.centerStart, child: Text('File')),
      ),
    );

    flatList.add(
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Align(alignment: AlignmentDirectional.centerStart, child: Text('Cancel')),
      ),
    );

    return flatList;
  }

  @override
  Widget build(BuildContext context) {
    final textButtons = _prepareTextButtons(context); // リストを生成

    return SizedBox(
      height: MediaQuery.of(context).size.height > 500 ? MediaQuery.of(context).size.height * 0.8 : null,
      child: Scrollbar(
        radius: const Radius.circular(10),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: textButtons.length,
          itemBuilder: (context, index) {
            return textButtons[index];
          },
        ),
      ),
    );
  }
}
// SingleChildScrollView + .map((each){}).toList にするとかなりパフォーマンスが低くなった

/// ダウンロード済みのモデルファイル名の一覧を取得する
Future<List<String>> _getDownloadedModelNames() async {
  print('${DateTime.now()}🤧ダウンロード済みのモデルファイル一覧を取得します！');
  final modelDir = await navigateVvmDirectory();

  if (!await modelDir.exists()) {
    print('${DateTime.now()}🤧modelフォルダがまだありませんでした！');
    return [];
  }
  final fileSystemEntityList = modelDir.listSync(); // フォルダが存在しないのに実行すると壊れる
  final fileNameList = <String>[];
  for (final each in fileSystemEntityList) {
    if (each is File) {
      final fileName = path.basename(each.path);
      fileNameList.add(fileName);
    }
  }
  print('${DateTime.now()}🤧取得しました！${fileNameList.toString()}');
  return fileNameList;
}
