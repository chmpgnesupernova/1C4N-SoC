#!/usr/bin/env bash
# 커밋의 CI 실행을 기다리고, 결과와 테스트 단계 로그를 출력한다.
# 사용: bash scripts/ci_wait.sh [sha]
set -uo pipefail
repo=chmpgnesupernova/1c4n-soc
sha=$(git rev-parse "${1:-HEAD}")
id=; status=; concl=
for i in $(seq 1 60); do
  line=$(gh api "repos/$repo/actions/runs?head_sha=$sha&per_page=1" \
         --jq '.workflow_runs[0] | "\(.id) \(.status) \(.conclusion)"' 2>/dev/null)
  read -r id status concl <<<"$line"
  [[ "$status" == completed ]] && break
  sleep 15
done
echo "run=$id status=$status conclusion=$concl"
job=$(gh api "repos/$repo/actions/runs/$id/jobs" --jq '.jobs[0].id')
gh api "repos/$repo/actions/jobs/$job/logs" 2>/dev/null \
  | sed -E 's/^[0-9T:.Z-]+ //; s/\x1b\[[0-9;]*m//g' \
  | awk '/^##\[group\]Run bash scripts\/ci.sh/{on=1;next} /^##\[group\]Run actions\/upload/{on=0} on' \
  | grep -v '^##\[' | tail -n "${TAIL:-150}"
[[ "$concl" == success ]]
