import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/dialogue_service.dart';
import '../services/word_service.dart';
import 'word_sheet.dart';

/// 문장의 내용어(레마) 칩 — 단어장에 있는 말은 누르면 단어 시트, 없는 말은 회색(사용자 지시 2026-11-04 "문장 레마별로 단어장이랑 연결").
/// 같은 기본형은 한 번만. 단어장에 없는 레마 목록은 uk 세션이 채운다(data/review/write/missing_lemmas.csv). 일본어앱에서 옮김.
class LemmaChips extends StatelessWidget {
  final DialogueTurn turn;
  final bool compact;
  const LemmaChips({super.key, required this.turn, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final seen = <String>{};
    final lemmas = [for (final l in turn.lemmas) if (seen.add(l.base.toLowerCase())) l];
    if (lemmas.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<Map<String, WordEntry>>(
      key: ValueKey('${turn.num}:${turn.tl}'),
      future: WordService.instance.byLemmas(lemmas.map((l) => l.base)),
      builder: (context, snap) {
        final found = snap.data ?? const {};
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final l in lemmas)
              _Chip(
                label: l.base,
                gloss: switch (found[l.base]) { final WordEntry e => chipGloss(e), _ => null },
                compact: compact,
                onTap: found[l.base] == null ? null : () => showWordSheet(context, found[l.base]!),
              ),
            if (snap.connectionState == ConnectionState.done && found.isEmpty)
              Padding(padding: const EdgeInsets.only(top: 2), child: Text(tr('단어장에 없는 말'), style: const TextStyle(fontSize: 10, color: AppColors.muted))),
          ],
        );
      },
    );
  }
}

/// 칩에 보일 짧은 뜻 — 뜻 전체를 낱말로 찾아 옮긴 **뒤** 첫 뜻만 자른다.
/// 먼저 자르면 「권리/법」의 「권리」가 번역 묶음에 없어 한국어로 나오거나 같은 글자의 화면 문구 번역이 붙는다(12-26).
/// 괄호 안의 쉼표·빗금에서는 자르지 않는다.
String chipGloss(WordEntry e) {
  final s = UiLang.trWord(e.ko, e.word);
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if ('(（'.contains(c)) depth++;
    if (')）'.contains(c)) depth--;
    if (depth <= 0 && i > 0 && ',;·/、，；／'.contains(c)) return s.substring(0, i).trim();
  }
  return s.trim();
}

class _Chip extends StatelessWidget {
  final String label;
  final String? gloss;
  final bool compact;
  final VoidCallback? onTap;
  const _Chip({required this.label, this.gloss, this.compact = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: compact ? 3 : 4),
        decoration: BoxDecoration(
          color: on ? AppColors.washi : AppColors.washiDeep,
          border: Border.all(color: on ? AppColors.beni.withValues(alpha: 0.7) : AppColors.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: TextStyle(fontSize: compact ? 12 : 13.5, fontWeight: FontWeight.w800, color: on ? AppColors.sumi : AppColors.muted)),
          if (gloss != null && gloss!.isNotEmpty) ...[
            const SizedBox(width: 5),
            Text(gloss!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: compact ? 10 : 11, color: AppColors.sumiLight)),
          ],
        ]),
      ),
    );
  }
}
