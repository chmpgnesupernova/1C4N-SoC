# ci.sh 가 source 한다. 단계를 추가할 때 여기에 run 한 줄을 넣는다.
run soc_map   python3 sw/map/gen_map.py --check
run cpu       python3 verif/cpu/run_cpu_tests.py --random 300
run board     python3 verif/board/run_board_tests.py
run soc       python3 verif/soc/run_soc_tests.py
run app       python3 verif/app/run_app_tests.py --n 60
