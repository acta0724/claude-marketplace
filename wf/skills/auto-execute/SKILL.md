---
name: auto-execute
description: |
    Planが承認された後、全ステップを自動で遂行するオーケストレーターです。
    worktree作成 → 実装 → 品質チェック → PR作成 → レビューまで一気通貫で実行します。
    Trigger: plan approved, execute plan, 自動実行, plan completed
model: opus
---

## Description
承認されたPlanの各ステップを自律的に遂行し、PR作成・レビューまで完了するオーケストレーターです。
各ステップはcold-start実行可能な自己完結型として扱い、コンテキスト枯渇に強い設計です。

## Execution Flow

### Phase 1: Plan解析
承認されたPlanを読み取り、実行計画を構築する。

1. タスクリスト（TaskList）から承認済みPlanのステップを取得
2. 各ステップの依存関係を分析
3. 並列実行可能なステップを特定
4. TaskCreate で各ステップをタスクとして登録（未登録の場合）

### Phase 2: Worktree作成
`wf:worktree` スキルを呼び出し、隔離された作業ブランチを作成する。

```bash
gh wt add <branch-name>
```

- branch名はPlanの内容から適切に命名（slashは使わない）
- 既にworktree内にいる場合はスキップ

### Phase 3: ステップ順次実行
Planの各ステップを順番に実行する。

**各ステップの実行サイクル:**
1. TaskUpdate → `in_progress`
2. ステップの内容に従い実装を行う
3. 実装が正しいか簡易確認（ビルド通過等）
4. TaskUpdate → `completed`
5. 次のステップへ

**並列実行:**
依存関係のないステップが複数ある場合は、Agentツール（isolation: worktree）で同時実行する。

**エラーハンドリング:**
- ビルド/テスト失敗: エラーログを分析し修正を試みる（最大3回）
- 3回連続失敗: 停止してユーザーに状況を報告し判断を仰ぐ

### Phase 4: 品質ゲート
全ステップ完了後、`wf:verification-loop` を実行する。

- 全項目 PASS → Phase 5 へ
- FAIL の項目あり → 問題を修正し再実行（最大2回）
- 2回修正しても FAIL → ユーザーに報告

### Phase 5: PR作成
`wf:commit-push-pr-flow` を実行する。

- verification-loop は Phase 4 で完了済みなのでスキップ可
- process-commit で変更を論理的な単位に分割コミット
- PR作成・push

### Phase 6: レビュー
`wf:review-flow` を実行する。

- code-reviewer, security-reviewer, QA, deslop, fixci を並列実行
- Review Summary を出力
- Pair Programming Session を開始

## Context Management
長いPlanの場合、以下のタイミングで `wf:strategic-compact` を実行する:
- Phase 3 のステップ間（3ステップごと、または大きなステップの後）
- Phase 4 完了後、Phase 5 開始前

compact前に必ず以下を保存する:
- 完了済みステップの一覧 → タスクリスト
- 次に実行すべきステップ → タスクリスト
- 重要な決定事項 → メモリファイル

## Recovery Protocol
compact後やエラー後に再開する場合:
1. TaskList で進捗を確認
2. git status / git log で現在の作業状態を確認
3. 未完了の最初のステップから再開

## Notes
- このスキルは他のwfスキルを内部的にチェーン呼び出しする
- ユーザーの介入なしで最後まで実行することを目指す
- ただしCRITICALな問題や3回連続失敗時はユーザーに判断を仰ぐ
