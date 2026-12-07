remove_clock [get_clocks {clk_int}]

read_constraint ../sdc/pad_sdc.sdc


#
report_timing -max_delay true -modes {default} -corners {slow} -max_paths 5 > ../nitro_reports/setup_timimg.rpt

set_analysis_corner -corner fast -enable true

report_analysis_corner
report_mcmm_scenarios
report_timing -min_delay true -modes {default} -corners {fast} -max_paths 5 > ../nitro_reports/hold_timimg.rpt

check_design > ../nitro_reports/check_design.rpt
report_drc

report_placement
report_power

check_design -check {route_power} -messages all -clear false > ../nitro_reports/route_power.rpt

check_design -check {cells placement pins} -messages all > ../nitro_reports/cells_placement.rpt

check_route_power -partition cpu_padded -check {pg_nets cell_pins} > ../nitro_reports/check_power.rpt

# 배선 쇼트와 배선 규칙 위반
check_design -check {routing} > ../nitro_reports/routing.rpt

# 오픈·미연결 넷과 핀. 앞 검사 마커 유지
check_design -check {nets pins} -clear false > ../nitro_reports/nets_pins.rpt


report_clock_timing -type latency \
    -clocks [get_clocks clk_int] \
    -corners {slow} -setup true \
    -nworst 5 -verbose true > ../nitro_reports/latency.rpt


report_clock_timing -type skew \
    -clocks [get_clocks clk_int] \
    -corners {fast} -hold true \
    -include_uncertainty_in_skew false \
    -nworst 5 -verbose true > ../nitro_reports/skew.rpt

report_timing -max_delay true -corners {slow}  -slack_less_than 0 -max_paths 1000 > ../nitro_reports/slack_setup_viol.rpt

report_timing -min_delay true -corners {fast} \
    -slack_less_than 0 -max_paths 1000 > ../nitro_reports/slack_hold_viol.rpt