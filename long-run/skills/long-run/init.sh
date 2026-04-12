#!/usr/bin/env bash
# long-run skill: セッション開始儀式
# 役割: 現在地の確認・タスク一覧の提示・ゴール確認を1コマンドで
set -euo pipefail

echo "=== long-run: session ritual ==="
echo
echo "[pwd]"
pwd
echo
echo "[git status]"
git status --short || echo "(not a git repo)"
echo
echo "[recent commits]"
git log --oneline -10 2>/dev/null || echo "(no commits yet)"
echo
echo "[feature_list.json]"
if [[ -f feature_list.json ]]; then
  cat feature_list.json
else
  echo "(missing) -> テンプレから feature_list.json を生成してください"
fi
echo
echo "[progress.log (tail)]"
if [[ -f progress.log ]]; then
  tail -20 progress.log
else
  echo "(missing) -> 本セッションから書き始めます"
fi
echo
echo "=== ritual complete. ゴールを1行で言語化してから Phase 1 へ ==="
