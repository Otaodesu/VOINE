import 'package:material_ui/material_ui.dart';

/// Snackbarの中に表示してAudioQuery編集画面に誘導するためのウィジェット。名前決まらん。バナー広告のようにひょこひょこ表示するからEditorAdvertisingBar？
class EditorEntranceBar extends StatelessWidget {
  const EditorEntranceBar({super.key, required this.onSnackBarButtonPressed});

  final void Function(EditSheetPageEnum) onSnackBarButtonPressed;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      onDestinationSelected: (int index) {
        if (EditSheetPageEnum.fromId(index) != EditSheetPageEnum.closePage) {
          onSnackBarButtonPressed(EditSheetPageEnum.fromId(index));
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      },
      selectedIndex: EditSheetPageEnum.closePage.id,
      destinations: const <Widget>[
        NavigationDestination(icon: Icon(Icons.show_chart_rounded), label: 'アクセント'),
        NavigationDestination(icon: Icon(Icons.height_rounded), label: 'ｲﾝﾄﾈｰｼｮﾝ'),
        NavigationDestination(icon: Icon(Icons.text_rotation_none_rounded), label: '長さ'),
        NavigationDestination(icon: Icon(Icons.tune_rounded), label: '話速など'),
        NavigationDestination(icon: Icon(Icons.close_rounded), label: '閉じる'),
      ],
    );
  }
}

/// どのページが選択されたかenumで受け渡すとかっこよさそうなので作った。
enum EditSheetPageEnum {
  accentEditPage(0),
  intonationEditPage(1),
  lengthEditPage(2),
  parameterEditPage(3),
  closePage(4);

  const EditSheetPageEnum(this.id);

  final int id;

  static EditSheetPageEnum fromId(int id) {
    return EditSheetPageEnum.values.firstWhere((e) => e.id == id, orElse: () => throw ArgumentError('Invalid id: $id'));
  }
}
