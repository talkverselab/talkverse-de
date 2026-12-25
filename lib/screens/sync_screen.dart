import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/spanish_decor.dart';

/// 그림(장면 컷·단어 그림) 내려받기 화면 — 먼저 개수·크기를 보이고 묻는다. 「지금 받기」를 누르기 전에는 받지 않는다(외부 리뷰 12-13).
/// 「나중에」·「멈추기」 = 정말 멈추고, 다음에 켤 때 묻지 않는다. 남은 그림은 프로필 · 설정에서 이어 받는다(12-25).
/// 받다가 못 받은 그림이 있으면 개수를 알리고 「다시 받기」.
/// [next] 가 있으면 켤 때 화면(끝나면 그리로), 없으면 설정에서 연 화면(끝나면 닫을 수 있다).
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 한 번 지나갔으면 다시 보이지 않는다 — 화면 언어를 바꾸면 앱 뿌리가 새로 그려져 내려받기 화면이 다시 나오던 것(NOTICES 12-10 00:55, id 1b633d7 방식)
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

enum _Step { checking, offline, ask, loading, failed, done }

class _SyncScreenState extends State<SyncScreen> {
  final _sync = ContentSync.instance;
  late final bool _fromSettings = widget.next == null;
  late _Step _step = _fromSettings ? _Step.checking : _Step.ask;
  late (int, int) _size = _sync.estimate; // 받는 동안 줄어들지 않게 시작할 때 값

  @override
  void initState() {
    super.initState();
    if (_fromSettings) _check();
  }

  @override
  void dispose() {
    if (_step == _Step.loading) _sync.later().ignore(); // 뒤로 가기로 나가도 멈춘다
    super.dispose();
  }

  Future<void> _check() async {
    if (_step != _Step.checking) setState(() => _step = _Step.checking);
    final ok = await _sync.check();
    if (!mounted) return;
    setState(() {
      _size = _sync.estimate;
      _step = !ok ? _Step.offline : _size.$1 == 0 ? _Step.done : _Step.ask;
    });
  }

  int _run = 0; // 멈춘 뒤 바로 다시 받으면, 먼저 것이 끝날 때 새로 받는 화면을 바꾸지 않게

  Future<void> _start() async {
    final run = ++_run;
    setState(() {
      _size = _sync.estimate;
      _step = _Step.loading;
    });
    await _sync.download();
    if (!mounted || run != _run || _step != _Step.loading) return;
    final left = _sync.estimate;
    if (left.$1 == 0 && !_fromSettings) return _go();
    setState(() {
      _size = left;
      _step = left.$1 == 0 ? _Step.done : _Step.failed;
    });
  }

  /// 켤 때 화면의 「나중에」·「그만 받고 앱 열기」·「앱 열기」.
  void _later() {
    _sync.later().ignore();
    _go();
  }

  void _go() {
    _step = _Step.done;
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next!,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  /// 설정에서 연 화면의 「멈추기」 — 남은 개수를 보이고 이어 받을 수 있게 둔다.
  void _pause() {
    _sync.later().ignore();
    setState(() {
      _size = _sync.estimate;
      _step = _Step.ask;
    });
  }

  void _close() => Navigator.of(context).pop();

  Widget _text(String s, {double size = 13, FontWeight? weight, Color color = AppColors.sumiLight}) =>
      Text(s, textAlign: TextAlign.center, style: TextStyle(fontSize: size, fontWeight: weight, color: color, height: 1.5));

  Widget _main(String label, VoidCallback onTap) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _sub(String label, VoidCallback onTap) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, minimumSize: const Size.fromHeight(46), side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  List<Widget> _body() {
    final size = _text(trf('그림 {0}장 · 약 {1}MB', [_size.$1, _size.$2]), size: 15, weight: FontWeight.w800, color: AppColors.sumi);
    const gap = SizedBox(height: 10), wide = SizedBox(height: 22);
    return switch (_step) {
      _Step.checking => const [Center(child: CircularProgressIndicator(color: AppColors.beni))],
      _Step.offline => [_text(tr('목록을 불러오지 못했어요. 인터넷 연결을 확인해 주세요.')), wide, _main(tr('다시 시도'), _check), gap, _sub(tr('닫기'), _close)],
      _Step.done => [_text(tr('그림을 모두 받았어요.')), if (_fromSettings) ...[wide, _sub(tr('닫기'), _close)]],
      _Step.ask => [
          size,
          if (!_fromSettings) ...[
            gap,
            _text(tr('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.')),
            const SizedBox(height: 6),
            _text(tr('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.')),
            const SizedBox(height: 6),
            _text(tr('「프로필 · 설정」에서 언제든 받을 수 있어요.')),
          ],
          wide,
          _main(tr('지금 받기'), _start),
          gap,
          _fromSettings ? _sub(tr('닫기'), _close) : _sub(tr('나중에'), _later),
        ],
      _Step.loading => [
          size,
          wide,
          ValueListenableBuilder<SyncProgress>(
            valueListenable: _sync.progress,
            builder: (context, p, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
              ),
              gap,
              Text('${p.done} / ${p.total}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ]),
          ),
          wide,
          _fromSettings ? _sub(tr('멈추기'), _pause) : _sub(tr('그만 받고 앱 열기'), _later),
        ],
      _Step.failed => [
          _text(trf('그림 {0}장을 받지 못했어요.', [_size.$1]), weight: FontWeight.w700, color: AppColors.beni),
          wide,
          _main(tr('다시 받기'), _start),
          gap,
          _fromSettings ? _sub(tr('닫기'), _close) : _sub(tr('앱 열기'), _later),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!_fromSettings && SyncScreen.passed && _step == _Step.ask) return widget.next!;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: _fromSettings ? AppBar(title: Text(tr('그림 내려받기'))) : null,
      body: SafeArea(
        child: Center(
          // 작은 화면(320×568)에서는 밀어서 본다
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (!_fromSettings) ...[
                  Center(child: GradText(tr('독일어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 28),
                  _text(_step == _Step.loading ? tr('그림을 내려받는 중') : tr('그림 내려받기'), size: 18, weight: FontWeight.w800, color: AppColors.sumi),
                  const SizedBox(height: 8),
                ],
                ..._body(),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
