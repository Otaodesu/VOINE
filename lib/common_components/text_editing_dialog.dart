import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:fluttertoast/fluttertoast.dart';

// 入力ダイアログ。プロジェクトのインポートとかに使う。『ダイアログでもテキスト入力がしたい』🥰.
class TextEditingDialog extends StatefulWidget {
  const TextEditingDialog({super.key, this.defaultText});
  final String? defaultText;

  @override
  State<TextEditingDialog> createState() => _TextEditingDialogState();
}

class _TextEditingDialogState extends State<TextEditingDialog> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  bool _isFilePickerAlreadyActive = false; // 二重実行によるPlatformException(already_active, File picker is already active~ 対策

  // ファイル選択画面を表示してテキストを取り込む
  Future<void> _importFromFile() async {
    setState(() {
      _isFilePickerAlreadyActive = true; // 💡必ず戻すこと！returnにご用心
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('読み込み中…'), // ダイアログの裏に隠れてしまうがそれはそれでwabisabiがある
        duration: Duration(seconds: 90), // 既知: 読み込み中に背景をタップしてダイアログを閉じると表示されっぱなしになる。ファイル選択に手間取っていると勝手に消える。
      ),
    );

    try {
      final result = await FilePicker.platform.pickFiles(); // 一部端末でDownloadのファイル選択すると例外。選択画面のままデバッグ停止→デバッグ開始でバグる。
      final path = result!.paths.first!; // ファイルを選択せず戻るとnullなので例外
      final contentText = File(path).readAsStringSync(); // テキストファイルでないとき例外
      _controller.text = contentText;
    } catch (e) {
      await Fluttertoast.showToast(msg: '🐸 読めません！\n$e');
      print('🤗いったいどのへんで例外になったのでしょう？: $e');
    }
    // ↕️時間経過あり
    if (mounted) {
      setState(() {
        _isFilePickerAlreadyActive = false;
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
    // resultをnullチェック、文字列以外ならcatchして、そうだfalseに戻さないと…→結局どの関数もexceptionじゃないか！もうブチギレですよ！→巨大try-catch爆誕、そして迷宮へ…
  }

  // クリップボードから貼り付ける
  Future<void> _loadFromClipboard() async {
    final clipboardData = await Clipboard.getData('text/plain');
    _controller.text = clipboardData?.text ?? '';
  }

  @override
  void initState() {
    super.initState();

    _controller.text = widget.defaultText ?? ''; // TextFormFieldに初期値を代入する.
    _focusNode.addListener(() {
      // フォーカスが当たったときに文字列が選択された状態にする.
      if (_focusNode.hasFocus) {
        _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: TextFormField(
      autofocus: true, // ダイアログが開いたときに自動でフォーカスを当てる.
      focusNode: _focusNode,
      controller: _controller,
      maxLines: null, // Nullにすると複数行の入力ができる。《セリフを追加する》のためにnullにしたがJSONインポート時はごちゃつく.
      onFieldSubmitted: (_) {
        // エンターを押したときに実行される.
        Navigator.of(context).pop(_controller.text);
      },
    ),
    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Tooltip(
                message: 'クリップボードから貼り付ける',
                child: IconButton(onPressed: _loadFromClipboard, icon: const Icon(Icons.paste_rounded)),
              ),
              Tooltip(
                message: 'ファイルを読み込む',
                child: IconButton(
                  onPressed: _isFilePickerAlreadyActive ? null : _importFromFile,
                  icon: const Icon(Icons.folder_open_outlined), // アイコンがopenしてない…？
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(_controller.text);
            },
            child: const Text('完了', textAlign: TextAlign.end),
          ),
        ],
      ),
    ],
  );
}

// ↑の入力ダイアログを呼び出す関数.
Future<String?> showEditingDialog(BuildContext context, String defaultText) async {
  final whatYouInputted = await showDialog<String>(
    context: context,
    builder: (context) => TextEditingDialog(defaultText: defaultText),
  );

  return whatYouInputted;
}
