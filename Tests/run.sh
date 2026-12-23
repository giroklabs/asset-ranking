#!/bin/sh
# 순위 계산 시험. 통계 자료를 바꾼 뒤 꼭 돌린다: sh Tests/run.sh
cd "$(dirname "$0")/.." && T=$(mktemp -d) && swiftc -o "$T/t" AssetRanking/NetWorthDistribution.swift Tests/main.swift && "$T/t"; S=$?; rm -rf "$T"; exit $S
