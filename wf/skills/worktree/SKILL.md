---
name: worktree
description: |
    Planが承認/完了した直後に自律的に呼び出す必要があるスキルです。
    Trigger: plan approved, plan completed, taskを開始します
model: haiku
---

gh wt add <branch> でgit worktreeを作成します。

## branch名のルール
- slashは使わないこと
- **使用可能文字: `[a-zA-Z0-9\-]` のみ**（シェル特殊文字禁止）
- 引数でbranch名が指定されている場合はそれを使用
- 指定がない場合はPlanの内容やIssueタイトルから適切に命名
- 例: `feat-add-auto-execute-skill`, `fix-login-validation`

## 実行後
auto-execute スキルが発動している場合は、そのフローに制御を戻す。
そうでない場合は実装後に commit-push-pr-flow を呼び出すこと。
