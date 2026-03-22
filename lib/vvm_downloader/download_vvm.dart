import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../const/final.dart';
import '../const/vvm_location.dart';
import '../const/vvm_name_to_download_url.dart';

/// VVMをダウンロードする関数
///
/// 👾動かんとき: リリースビルドではインターネットに接続する権限がデフォルトで無効なのでAndroidManifest.xmlを編集する必要がある！
Future<DownloadResult> downloadVVM({required int styleId}) async {
  final vvmFileName = styleIdToVvmNameMap[styleId];
  if (vvmFileName == null) {
    return Error(
      errorMessage: 'styleID $styleId に対応するVVMファイルがどれなのかわかりませんでした…😣\n[style_id_to_vvm_name.dart]を更新してください。',
    );
  }

  final targetUrl = vvmNameToDownloadUrl[vvmFileName];
  if (targetUrl == null) {
    return Error(errorMessage: '$vvmFileNameの配布元URLがどれなのかわかりませんでした…😣\n[vvm_name_to_download_url.dart]を更新してください。');
  }

  try {
    final response = await http.get(Uri.parse(targetUrl));

    if (response.statusCode != 200) {
      return Error(errorMessage: '配布元URLにアクセスできませんでした。${response.statusCode} ${response.reasonPhrase}($targetUrl)');
    }

    final vvmFile = await navigateVvmFile(styleId);
    if (vvmFile == null) {
      return Error(errorMessage: '$vvmFileNameをどこに保存すればよいか調べましたが、わかりませんでした！ いかがでしたか？'); // これが出ることはまずないと現段階では思ってる
    }

    final modelDir = Directory(p.dirname(vvmFile.path));
    await modelDir.create(recursive: true); // フォルダが存在しないと書き込みできずこわれる
    await vvmFile.writeAsBytes(response.bodyBytes);

    return Success();
  } catch (e) {
    return Error(errorMessage: '例外が発生しました。${e.toString()}');
  }
}

/// 😯直和型: DownloadResult型と思いきや実際にはSuccess型もしくはError型なので、if(result is Error) のようにできる。型のenumみたいな？
sealed class DownloadResult {}

class Success extends DownloadResult {}

class Error extends DownloadResult {
  Error({required this.errorMessage});

  final String errorMessage;
}
