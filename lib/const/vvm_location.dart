import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'final.dart';

Future<Directory> navigateVvmDirectory() async {
  return Directory('${(await getApplicationSupportDirectory()).path}/model/vvm-0_16_4');
}

/// 実際にファイルが保存されているかにかかわらず返すので取り扱い注意！
Future<File?> navigateVvmFile(int styleId) async {
  final modelName = styleIdToVvmNameMap[styleId];
  if (modelName == null) {
    print('このstyleId: $styleIdに対応するvvmファイルがどれなのかわかりません😫 [style_id_to_vvm_name.dart]を更新してください！');
    return null;
  }

  final modelDir = await navigateVvmDirectory();
  final filePath = p.join(modelDir.path, modelName);
  return File(filePath);
}
