import 'package:material_ui/material_ui.dart';

import 'chunk_duration_card.dart';

/// アプリ全体の設定を管理するページ
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('設定')),
      body: SingleChildScrollView(
        padding: .all(8),
        child: Column(mainAxisAlignment: .start, children: [ChunkDurationCard()]),
      ),
    );
  }
}
