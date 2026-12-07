get_clocks

# 3. 기존 clk_int 삭제
remove_clock [get_clocks clk_int]

# 4. 수정한 SDC 적용
source ../sdc/pad_sdc.sdc

# 5. 재생성된 클럭에 실제 CTS 지연 반영
set_propagated_clock -objects [get_clocks clk_int]

# 6. 타이밍 재계산
update_timing

# 7. 새 클럭 조건과 라이브러리 상태 확인
report_clock
report_analysis_corner
report_missing_lib_arcs

# Setup 최악 5개
report_timing -max_delay true -corners {slow} -max_paths 5

# Hold 최악 5개
report_timing -min_delay true -corners {fast} -max_paths 5

# Setup 음수 slack 조회
report_timing -max_delay true -corners {slow} \
    -slack_less_than 0 -max_paths 1000

# Hold 음수 slack 조회
report_timing -min_delay true -corners {fast} \
    -slack_less_than 0 -max_paths 1000