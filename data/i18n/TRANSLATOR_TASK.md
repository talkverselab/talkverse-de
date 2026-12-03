# Translator task (German-learning app, interface strings)

You translate the app's Korean interface strings into ONE language (the code given to you). Work only in /Users/talkverse/talkverse/de. Create or complete exactly one file: `data/i18n/tr/<code>.json`. Do not touch any other file; do not commit; do not run any publish or build command.

1. Read `data/i18n/TRANSLATE_BRIEF.md` fully and follow it (tone, terms, placeholders, self-check).
2. Source: `data/i18n/ui_src.json` → `{"s": [Korean sentences…], "t": [templates…]}` (it may be a dict or a list — look). Output layout must equal the existing `data/i18n/tr/en.json`: `{"s": {"<Korean source>": "<translation>", …}, "t": {…}}` with every source key present exactly as in ui_src.json (same characters, same order).
3. If `data/i18n/tr/<code>.json` already exists (en, ja), keep its existing translations and add only the missing keys.
4. German-app specifics: the app teaches German. Keep German words and example sentences as they are. A string that is only a Hangul reading of German → `""`. Placeholders `{0}`, `{1}` stay unchanged and all appear in the translation. All entries under `t` are developer log lines → `""`. Product words: 「이용권」 = pass (lifetime pass), 「절벽구간」 = cliff zone / the natural equivalent, 「회화」 = conversation/dialogue, 「언어감각」 = language sense. Levels L0–L4 stay as is. Use the script and wording native speakers actually use in apps (zh-Hant = Traditional Chinese with Taiwan vocabulary; fil = Filipino; ms = Malay; my = Burmese; km = Khmer; lo = Lao; uz = Uzbek in Latin script; kk = Kazakh in Cyrillic; mn = Mongolian in Cyrillic).
5. Work in chunks if needed (write the file with a small Python script or in parts), then run the self-check until it passes: `python3 tools/i18n/check_tr.py <code>` (exit code 0, no missing keys / placeholder errors). Validate JSON.
6. Reply in at most 3 lines: number of strings translated, check result, and any source strings you could not translate with confidence (quote up to 5).

Extra notes (from earlier runs): the brand is written 「Talkverse」 in every language (토크버스 = Talkverse, never "Talk Bus"). 「성 점」 = the small coloured dot that marks a German noun's grammatical gender (not a score). 금·목·수·월·화·토·일 are weekday abbreviations. If the file already holds some translations (seeded from a sister app), keep them and add only the missing keys.
