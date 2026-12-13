import 'package:material_ui/material_ui.dart';

// 本家のchat.dartを見た。mainがスッキリしていい感じ。なんていう書き方かは知らん.
// TapとPressには明確な使い分けがある的な記載を見たような見てないような….
class AppBarForChat extends StatelessWidget implements PreferredSizeWidget {
  const AppBarForChat({
    super.key,
    required this.onPlayTap,
    required this.onStopTap,
    required this.onHamburgerPress, // 🍔はプレスするものだからPress.
  });

  final VoidCallback onPlayTap;
  final VoidCallback onStopTap;
  final VoidCallback onHamburgerPress;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('非公式のプロジェクト'),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(20), // 逆に出っ張らせたいんやが？超難しそう？.
        bottomRight: Radius.circular(20),
      ),
    ),
    actions: [
      Tooltip(
        message: '先頭から連続再生する',
        child: IconButton(
          icon: const Icon(Icons.play_arrow_rounded), // ←←エディターにアイコンのプレビュー出るのヤバくね！？.
          onPressed: onPlayTap,
        ),
      ),
      Tooltip(
        message: '再生を停止する',
        child: IconButton(icon: const Icon(Icons.stop_rounded), onPressed: onStopTap),
      ),
      Tooltip(
        message: 'プロジェクトのオプションを表示する',
        child: IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: onHamburgerPress),
      ),
    ],
  );
  // SliverAppBarにしたいよね😙→2時間経過→ぜんぜんわからん！😫.
  // SliverToBoxAdapter{child: SizedBox{height: 2000,child: Chat()}}}でそれっぽいとこまでいったけど、構造上求めるものはできへんのちゃうか？😨.
}
