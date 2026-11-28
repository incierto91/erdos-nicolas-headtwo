#!/usr/bin/env bash
# Rebuilds the computational evidence. Default: search n <= 1e9 (~1 CPU-minute). `./run_all.sh --full`: n <= 1e10 (~10 CPU-minutes).
# Needs gcc with OpenMP (tested 14.2.0) and python3 (tested 3.13.5).
set -euo pipefail
cd "$(dirname "$0")"; export OMP_NUM_THREADS="${THREADS:-2}"
HI=1000000000; [ "${1:-}" = "--full" ] && HI=10000000000
mkdir -p build logs
python3 -m venv .venv && .venv/bin/pip -q install -r requirements.txt; PY=.venv/bin/python
gcc -O2 -fopenmp -o build/en_sieve src/en_sieve.c -lm; gcc -O2 -fopenmp -o build/lift src/lift.c -lm
echo "== exhaustive search 2..$HI (dual form, bound m <= tau(n) asserted)"
nice ./build/en_sieve 2 $HI 4096 $OMP_NUM_THREADS > logs/log_en_sieve.txt
$PY py/check_en.py logs/log_en_sieve.txt | tee logs/log_check_en.txt
echo "== lift search n = N*q (q prime, q does not divide N, N <= 1e7, q unbounded)"
nice ./build/lift 10000000 > logs/lift_1e7.raw
awk '$1=="LIFT"{print $2}' logs/lift_1e7.raw | sort -un > logs/lift_1e7_n.txt; wc -l < logs/lift_1e7_n.txt | sed 's/^/unique n found: /'
echo "== definitions and head-two theorem (n <= 2e6)"
$PY py/check_defs.py 100000 2000000 | tee logs/log_check_defs.txt
echo "== the 27 known terms"
$PY py/check27.py | tee logs/log_check27.txt
echo "ALL CHECKS PASSED"
