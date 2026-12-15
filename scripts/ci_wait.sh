#!/usr/bin/env bash
# 커밋의 CI 실행을 기다리고, job 별 결과와 시험 단계 로그를 출력한다.
# 사용: bash scripts/ci_wait.sh [sha]      (TAIL=n 으로 job 마다 보여 줄 줄 수)
set -uo pipefail
repo=chmpgnesupernova/1c4n-soc
sha=$(git rev-parse "${1:-HEAD}")
id=; status=; concl=
for i in $(seq 1 120); do
  line=$(gh api "repos/$repo/actions/runs?head_sha=$sha&per_page=1" \
         --jq '.workflow_runs[0] | "\(.id) \(.status) \(.conclusion)"' 2>/dev/null)
  read -r id status concl <<<"$line"
  [[ "$status" == completed ]] && break
  sleep 20
done
echo "run=$id status=$status conclusion=$concl"
gh api "repos/$repo/actions/runs/$id/jobs" --jq '.jobs[] | "\(.id) \(.name) \(.conclusion)"' |
while read -r job name jc; do
  echo "== job $name: $jc"
  gh api "repos/$repo/actions/jobs/$job/logs" 2>/dev/null \
    | sed -E 's/^[0-9T:.Z-]+ //; s/\x1b\[[0-9;]*m//g' \
    | awk '/^##\[group\]Run (bash scripts\/ci|export PATH)/{on=1;next} /^##\[group\]Run actions\/upload|^Post job/{on=0} on' \
    | grep -v '^##\[' | tail -n "${TAIL:-60}"
done
[[ "$concl" == success ]]
