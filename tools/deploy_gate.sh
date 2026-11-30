#!/usr/bin/env bash
# 部署硬闸门（T32）：跑仓外 deploy_roll.sh，按「退出码 + SCP_OK 关键词」双判。
#
# 存在的理由 —— 旧写法 `bash /c/Users/Public/deploy_roll.sh | grep -aE ... | tail -4`：
#   ① 管道让 $? 变成 tail 的退出码 ⇒ deploy 失败不可见；
#   ② 关键词一个都没命中时整段静默（没有任何输出）；
#   ③ 不看 deploy_roll.sh 的 rc，失败后仍继续推 tools/、重启节点 ⇒「按旧代码跑」。
# 另：deploy_roll.sh 在仓外（C:/Users/Public/），未版本化，所以这里显式检查存在性。
#
# 用法：
#   bash tools/deploy_gate.sh                      # 默认 /c/Users/Public/deploy_roll.sh
#   bash tools/deploy_gate.sh /tmp/fake_roll.sh    # 测试/替换入口
#   DEPLOY_ROLL=/path/to/roll.sh bash tools/deploy_gate.sh
# 退出码：0=通过；1=失败（含 rc 非零、缺 SCP_OK、入口不存在）
set +u

ROLL="${1:-${DEPLOY_ROLL:-/c/Users/Public/deploy_roll.sh}}"
KEY='finished|failed|error:|SCP_OK'

if [ ! -f "$ROLL" ]; then
    echo "!! 闸门: 找不到 deploy 入口: $ROLL（仓外脚本，未版本化）"
    exit 1
fi

LOG="$(mktemp "${TMPDIR:-/tmp}/deploy_gate.XXXXXX")" || exit 1
# shellcheck disable=SC1090
bash "$ROLL" >"$LOG" 2>&1
RC=$?

if [ "$RC" -ne 0 ]; then
    echo "!! 闸门: deploy 失败 (rc=$RC) —— 日志 $LOG"
    grep -aE "$KEY" "$LOG" | tail -20 | sed 's/^/    /'
    echo "!! 中止：不继续推 tools/、不重启节点（避免按旧代码跑）"
    exit 1
fi

grep -aE "$KEY" "$LOG" | tail -6 | sed 's/^/    /'
if ! grep -aqE 'SCP_OK' "$LOG"; then
    echo "!! 闸门: rc=0 但日志里没有 SCP_OK —— 不能证明新包已上机"
    echo "   （grep 关键词可能被上游改掉；日志保留在 $LOG）"
    exit 1
fi

echo "   闸门: PASS (rc=0 + SCP_OK)"
exit 0
