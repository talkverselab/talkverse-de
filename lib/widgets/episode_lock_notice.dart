import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/entitlement.dart';

/// 잠긴 편을 열었을 때 본문 대신 보이는 안내(PAYWALL_SPEC §2) — 자물쇠 + 「이용권 보기」.
/// 편을 여는 화면(회화 편 화면·커리큘럼 연습 화면)이 직접 그리므로 어느 길로 들어와도(목록·커리큘럼·검색·링크) 같은 규칙이 막는다.
/// 잠겼는지는 CurriculumService.dialogueLocked 한 곳이 정한다.
class EpisodeLockNotice extends StatelessWidget {
  /// 결제 화면에서 돌아왔을 때 — 화면이 다시 그려 잠금이 풀렸는지 본다.
  final VoidCallback onReturn;
  const EpisodeLockNotice({super.key, required this.onReturn});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            tr('이용권으로 열리는 회화예요'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.sumi,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('ep-lock-pass'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.beni),
            onPressed: () async {
              await Entitlement.showPaywall(context);
              onReturn();
            },
            child: Text(tr('이용권 보기')),
          ),
        ],
      ),
    ),
  );
}
