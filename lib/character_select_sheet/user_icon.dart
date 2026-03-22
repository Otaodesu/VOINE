import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ユーザーアイコン設定機能

/// スタイルID-アイコンファイルパスのマップを取り出す
Future<Map<int, String>> loadUserIconMap() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString('user_icon_map'); // キーの変更時は要注意！

  if (jsonString == null) {
    return {};
  }

  final Map<String, dynamic> decodedMap = jsonDecode(jsonString);
  return decodedMap.map((key, value) => MapEntry(int.parse(key), value as String));
}

/// アイコンを取り込んで保存する
Future<void> pickAndRegisterUserIcon(int styleId) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile == null) {
    return;
  }
  final imageBytes = await pickedFile.readAsBytes();
  final md5Hash = md5.convert(imageBytes).toString();
  final fileExtension = path.extension(pickedFile.path);
  final fileName = '$md5Hash$fileExtension';

  final appDir = await getApplicationDocumentsDirectory();
  final iconsDir = Directory(path.join(appDir.path, 'user_icons'));
  if (!await iconsDir.exists()) {
    await iconsDir.create();
  }

  final newPath = path.join(iconsDir.path, fileName);
  await File(newPath).writeAsBytes(imageBytes);

  final userIconMap = await loadUserIconMap();
  userIconMap[styleId] = newPath;

  final Map<String, String> stringKeyMap = userIconMap.map((key, value) => MapEntry(key.toString(), value));
  final jsonString = jsonEncode(stringKeyMap);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('user_icon_map', jsonString); // キーの変更時は要注意!
}
