import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// ファイル書き出し機能のかわりに表示することにしたUI😖.
class AlternateOfKakidashi extends StatelessWidget {
  const AlternateOfKakidashi({
    super.key,
    required this.whatYouWantShow,
    required this.whatYouWantSetTitle,
    required this.whatWillFileExtensionBe,
  });

  /// 書き出すテキスト
  final String whatYouWantShow;

  /// タイトル。🤨： ファイルとして共有する際のファイル名になるわけではない
  final String whatYouWantSetTitle;

  /// ファイルとして共有する際の拡張子
  final String whatWillFileExtensionBe;

  void _saveOnClipboard() async {
    await Clipboard.setData(ClipboardData(text: whatYouWantShow));
    await Fluttertoast.showToast(msg: 'クリップボードにコピーしました');
  }

  void _shareAsFile() async {
    // 予言: ファイル名をカスタム可能にしたくなる。そしてファイル名に含まれた "/" で意図しないフォルダに保存してしまう。
    final folderPath = (await getTemporaryDirectory()).path;
    final fileName = '${DateFormat('yyyy-MM-dd_HHmmss').format(DateTime.now())}.$whatWillFileExtensionBe';
    final temp = File('$folderPath/$fileName');
    await temp.writeAsString(whatYouWantShow);

    await Share.shareXFiles([XFile(temp.path)]); // 共有ダイアログを表示する
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(whatYouWantSetTitle, overflow: TextOverflow.fade, softWrap: false),
    content: SelectableText(whatYouWantShow, style: const TextStyle(fontSize: 15)),
    actions: [
      Tooltip(
        message: 'すべてコピーする',
        child: IconButton(onPressed: _saveOnClipboard, icon: const Icon(Icons.copy_rounded)),
      ),
      Tooltip(
        message: 'ファイルにして保存する',
        child: IconButton(onPressed: _shareAsFile, icon: const Icon(Icons.folder_outlined)),
      ),
    ],
  );
} // GoogleKeepへの保存やコピー機能を搭載したがそういう処理はここに書かないはずだったのでは…？🤔.
