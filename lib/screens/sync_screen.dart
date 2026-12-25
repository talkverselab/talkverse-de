import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/spanish_decor.dart';

/// 시작 로딩 화면 — 그림(장면 컷·단어 그림)을 기기에 내려받는 동안 진행률을 보이고, 끝나면 홈으로.
/// 외부 리뷰 12-13: 묻지 않고 받지 않는다 — 먼저 크기를 보여 주고 「지금 받기 / 나중에」를 묻는다. 「나중에」는 받기를 멈춘다(lo 와 같게).
/// 받다가 못 받은 그림이 있으면 개수를 알리고 「다시 받기 / 앱 열기」.
class SyncScreen extends StatefulWidget {
  final Widget next;
  const SyncScreen({super.key, required this.next});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _left = false;
  /// 한 번 지나갔으면 다시 보이지 않는다 — 화면 언어를 바꾸면 앱 뿌리가 새로 그려져 내려받기 화면이 다시 나오던 것(NOTICES 12-10 00:55, id 1b633d7 방식)
  static bool passed = false;

  bool _started = false;
  int _failed = 0;

  void _start() {
    setState(() {
      _started = true;
      _failed = 0;
    });
    ContentSync.instance.download().then((_) {
      if (!mounted || _left) return;
      final p = ContentSync.instance.progress.value;
      final left = p.total - p.done;
      if (left > 0) {
        setState(() => _failed = left);
      } else {
        _go();
      }
    });
  }

  void _later() {
    ContentSync.instance.cancel(); // 「나중에」 = 정말 멈춘다
    _go();
  }

  void _go() {
    _left = true;
    passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (passed) return widget.next;
    final (n, mb) = ContentSync.instance.estimate;
    return Scaffold(
      backgroundColor: AppColors.washi,
      body: SafeArea(
        // 작은 화면(320×568)에서는 밀어서 본다
        child: Center(
          child: SingleChildScrollView(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ValueListenableBuilder<SyncProgress>(
                valueListenable: ContentSync.instance.progress,
                builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: GradText(tr('독일어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 28),
                  Text(_started ? tr('그림을 내려받는 중') : tr('그림 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  const SizedBox(height: 8),
                  Text(tr('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
                  if (!_started) ...[
                    const SizedBox(height: 14),
                    Text(trf('그림 {0}장 · 약 {1}MB', [n, mb]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    const SizedBox(height: 6),
                    Text(tr('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.5)),
                    const SizedBox(height: 22),
                    FilledButton(onPressed: _start, style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()), child: Text(tr('지금 받기'), style: const TextStyle(fontWeight: FontWeight.w800))),
                    const SizedBox(height: 10),
                    OutlinedButton(onPressed: _later, style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()), child: Text(tr('나중에'), style: const TextStyle(fontWeight: FontWeight.w700))),
                  ] else ...[
                  const SizedBox(height: 22),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
                  ),
                  const SizedBox(height: 10),
                  Text('${p.done} / ${p.total}   ·   ${trf('그림 {0}장 · 약 {1}MB', [n, mb])}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 28),
                  if (_failed > 0) ...[
                    Text(trf('그림 {0}장을 받지 못했어요.', [_failed]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.beni)),
                    const SizedBox(height: 10),
                    FilledButton(onPressed: _start, style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, shape: const StadiumBorder()), child: Text(tr('다시 받기'))),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton(
                    onPressed: _later,
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()),
                    child: Text(_failed > 0 ? tr('앱 열기') : tr('그만 받고 앱 열기'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  ],
                ]),
              ),
            ),
          )),
        ),
      ),
    );
  }
}
