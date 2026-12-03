import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import '../core/tr_text.dart';
import '../core/prefs.dart';
import '../core/l10n.dart';

/// 한글독음(발음 표기) 표시/숨김 전역 설정 — 모든 메뉴 공용.
/// (es 앱은 rd 필드가 이미 한글독음 데이터라 변환기 없이 표시만 제어)
class KoReadingPrefs {
  KoReadingPrefs._();

  static const _key = 'show_ko_reading';
  static final ValueNotifier<bool> show = ValueNotifier<bool>(false); // 기본 미표시(2026-11-07, 일본어앱 후리가나와 같음)

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    show.value = p.getBool(_key) ?? false;
  }

  static Future<void> toggle() async {
    show.value = !show.value;
    final p = await Prefs.getInstance();
    await p.setBool(_key, show.value);
  }

  /// 토글 — 표시로 켤 때 한 번 알린다(일본어앱 「힘들어도 후리가나를 보지 않고 익혀보세요」 의 독음판).
  static Future<void> toggleWithHint(BuildContext context) async {
    await toggle();
    if (show.value && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(tr('힘들어도 한글 독음을 보지 않고 익혀보세요')), duration: const Duration(seconds: 3)));
    }
  }
}

/// 앱바용 한글독음 토글 버튼 — 모든 메뉴 공통. 한국어가 아닌 화면에서는 독음을 보이지 않으므로 버튼도 없다.
class KoReadingToggleAction extends StatelessWidget {
  const KoReadingToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    if (!UiLang.showsKoReading) return const SizedBox.shrink();
    final base = IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return ValueListenableBuilder<bool>(
      valueListenable: KoReadingPrefs.show,
      builder: (context, on, _) {
        final color = on ? base : base.withValues(alpha: 0.35);
        return IconButton(
          tooltip: on ? tr('한글독음 숨기기') : tr('한글독음 표시'),
          onPressed: () => KoReadingPrefs.toggleWithHint(context),
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 1.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tr('한'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
                decoration: on ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 독음 텍스트 — 전역 설정이 꺼져 있거나 화면 언어가 한국어가 아니면 빈 위젯(한글을 못 읽는 사람에게 한글 독음은 뜻이 없다).
class KoReadingText extends StatelessWidget {
  const KoReadingText(
    this.reading, {
    super.key,
    this.style,
    this.textAlign,
  });

  final String reading;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: KoReadingPrefs.show,
      builder: (context, on, _) {
        if (!on || !UiLang.showsKoReading) return const SizedBox.shrink();
        // 독음은 번역하지 않는다 — 뜻풀이 번역 묶음의 낱말 뜻과 글자가 같아도(예: 「이」) 그대로 보인다
        return m.Text(reading, textAlign: textAlign, style: style);
      },
    );
  }
}
