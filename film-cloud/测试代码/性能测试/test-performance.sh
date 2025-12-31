#!/bin/bash

# 性能/压力测试脚本

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

BASE_URL="http://localhost:8080/api"

echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║      微服务系统性能压力测试            ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

# 1. 登录获取Token
echo -e "${YELLOW}1. 准备工作 - 登录获取Token${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

LOGIN_RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "admin",
        "password": "admin123"
    }')

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.data.token')

if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
    echo -e "${RED}✗ 登录失败，无法获取Token${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Token获取成功${NC}\n"

# 2. 健康检查
echo -e "${YELLOW}2. 系统健康检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

check_service() {
    local service_name=$1
    local url=$2

    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null "$url" 2>/dev/null)

    if [ "$HTTP_CODE" = "200" ]; then
        echo -e "  ${GREEN}✓${NC} $service_name"
    else
        echo -e "  ${RED}✗${NC} $service_name (HTTP $HTTP_CODE)"
    fi
}

check_service "Gateway     " "http://localhost:8080/actuator/health"
check_service "User Service" "http://localhost:8081/actuator/health"
check_service "Film Service" "http://localhost:8082/actuator/health"
check_service "Ticket Svc  " "http://localhost:8083/actuator/health"

echo -e ""

# 3. 基线测试
echo -e "${YELLOW}3. 基线测试（单线程，10个请求）${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

BASELINE_TOTAL_TIME=0
BASELINE_SUCCESS=0

for i in {1..10}; do
    START_TIME=$(date +%s%N)

    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance")

    END_TIME=$(date +%s%N)
    DURATION=$(( (END_TIME - START_TIME) / 1000000 ))
    BASELINE_TOTAL_TIME=$((BASELINE_TOTAL_TIME + DURATION))

    if [ "$HTTP_CODE" = "200" ]; then
        BASELINE_SUCCESS=$((BASELINE_SUCCESS + 1))
        echo -ne "${GREEN}.${NC}"
    else
        echo -ne "${RED}X${NC}"
    fi
done

BASELINE_AVG=$((BASELINE_TOTAL_TIME / 10))

echo -e "\n"
echo -e "  基线响应时间: ${CYAN}${BASELINE_AVG}ms${NC}"
echo -e "  成功率: ${GREEN}${BASELINE_SUCCESS}/10${NC}\n"

# 4. 性能测试函数
run_concurrent_test() {
    local CONCURRENCY=$1
    local TOTAL_REQUESTS=$2
    local TEST_NAME=$3

    echo -e "${YELLOW}测试: $TEST_NAME${NC}"
    echo -e "${BLUE}────────────────────────────────────────${NC}"
    echo -e "  并发数: ${CYAN}${CONCURRENCY}${NC}"
    echo -e "  总请求数: ${CYAN}${TOTAL_REQUESTS}${NC}\n"

    # 临时文件存储结果
    TEMP_DIR="/tmp/perf_test_$$"
    mkdir -p "$TEMP_DIR"

    START_TIMESTAMP=$(date +%s)

    # 并发发送请求
    for ((i=0; i<TOTAL_REQUESTS; i++)); do
        (
            REQ_START=$(date +%s%N)

            HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
                --max-time 30 \
                -H "Authorization: Bearer $TOKEN" \
                "${BASE_URL}/user/sysUser/instance" 2>/dev/null)

            REQ_END=$(date +%s%N)
            REQ_DURATION=$(( (REQ_END - REQ_START) / 1000000 ))

            echo "$HTTP_CODE,$REQ_DURATION" >> "$TEMP_DIR/results.csv"
        ) &

        # 控制并发数
        if [ $(( (i + 1) % CONCURRENCY )) -eq 0 ]; then
            wait
            echo -ne "${BLUE}[已发送 $((i + 1))/$TOTAL_REQUESTS]${NC}\r"
            sleep 0.1  # 每批之间增加100ms延迟
        fi
    done

    wait  # 等待所有请求完成

    END_TIMESTAMP=$(date +%s)
    TOTAL_TIME=$((END_TIMESTAMP - START_TIMESTAMP))

    echo -e "\n"

    # 统计结果
    SUCCESS_COUNT=$(grep "^200," "$TEMP_DIR/results.csv" 2>/dev/null | wc -l)
    FAILURE_COUNT=$(grep -v "^200," "$TEMP_DIR/results.csv" 2>/dev/null | wc -l)

    # 计算响应时间统计
    RESPONSE_TIMES=$(cut -d',' -f2 "$TEMP_DIR/results.csv" | sort -n)

    if [ -n "$RESPONSE_TIMES" ]; then
        MIN_TIME=$(echo "$RESPONSE_TIMES" | head -1)
        MAX_TIME=$(echo "$RESPONSE_TIMES" | tail -1)

        # 计算平均响应时间
        TOTAL_RESP_TIME=0
        COUNT=0
        while read -r time; do
            TOTAL_RESP_TIME=$((TOTAL_RESP_TIME + time))
            COUNT=$((COUNT + 1))
        done <<< "$RESPONSE_TIMES"
        AVG_TIME=$((TOTAL_RESP_TIME / COUNT))

        # 计算P95 (第95百分位)
        P95_INDEX=$(echo "$COUNT * 95 / 100" | bc)
        P95_TIME=$(echo "$RESPONSE_TIMES" | sed -n "${P95_INDEX}p")

        # 计算P99 (第99百分位)
        P99_INDEX=$(echo "$COUNT * 99 / 100" | bc)
        P99_TIME=$(echo "$RESPONSE_TIMES" | sed -n "${P99_INDEX}p")
    else
        MIN_TIME=0
        MAX_TIME=0
        AVG_TIME=0
        P95_TIME=0
        P99_TIME=0
    fi

    # 计算TPS/QPS
    if [ $TOTAL_TIME -gt 0 ]; then
        TPS=$((TOTAL_REQUESTS / TOTAL_TIME))
    else
        TPS=$TOTAL_REQUESTS
    fi

    SUCCESS_RATE=$((SUCCESS_COUNT * 100 / TOTAL_REQUESTS))

    # 输出结果
    echo -e "${MAGENTA}【性能指标】${NC}"
    echo -e "  总耗时: ${CYAN}${TOTAL_TIME}s${NC}"
    echo -e "  TPS/QPS: ${CYAN}${TPS}${NC} 次/秒"
    echo -e "  成功率: ${GREEN}${SUCCESS_RATE}%${NC} (${SUCCESS_COUNT}/${TOTAL_REQUESTS})"
    echo -e ""
    echo -e "${MAGENTA}【响应时间】${NC}"
    echo -e "  最小: ${CYAN}${MIN_TIME}ms${NC}"
    echo -e "  平均: ${CYAN}${AVG_TIME}ms${NC}"
    echo -e "  最大: ${CYAN}${MAX_TIME}ms${NC}"
    echo -e "  P95: ${CYAN}${P95_TIME}ms${NC}"
    echo -e "  P99: ${CYAN}${P99_TIME}ms${NC}"
    echo -e ""

    # 性能评估
    if [ $SUCCESS_RATE -lt 95 ]; then
        echo -e "${RED}⚠ 警告: 成功率低于95%，系统可能过载${NC}"
    elif [ $AVG_TIME -gt $((BASELINE_AVG * 3)) ]; then
        echo -e "${YELLOW}⚠ 警告: 平均响应时间是基线的3倍以上${NC}"
    elif [ $SUCCESS_RATE -ge 99 ] && [ $AVG_TIME -lt $((BASELINE_AVG * 2)) ]; then
        echo -e "${GREEN}✓ 性能良好: 高成功率且响应时间稳定${NC}"
    else
        echo -e "${YELLOW}✓ 性能可接受: 但有优化空间${NC}"
    fi

    echo -e ""

    # 清理临时文件
    rm -rf "$TEMP_DIR"

    # 返回统计数据（用于汇总报告）
    echo "$CONCURRENCY,$TOTAL_REQUESTS,$TPS,$SUCCESS_RATE,$AVG_TIME,$P95_TIME,$P99_TIME" >> /tmp/perf_summary.csv
}

# 初始化汇总文件
echo "Concurrency,Total_Requests,TPS,Success_Rate,Avg_Time,P95_Time,P99_Time" > /tmp/perf_summary.csv

# 5. 多级并发测试
echo -e "${YELLOW}4. 渐进式压力测试${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}\n"

# 低并发
run_concurrent_test 1 10 "超低并发测试 (1并发)"
sleep 3

# 低并发
run_concurrent_test 3 30 "低并发测试 (3并发)"
sleep 3

# 中并发
run_concurrent_test 10 100 "中并发测试 (10并发)"
sleep 5

# 高并发
run_concurrent_test 100 1000 "高并发测试 (100并发)"
sleep 5

# 极限并发
echo -e "${YELLOW}是否进行极限压力测试? (1000并发, 5000请求)${NC}"
echo -e "${RED}警告: 可能会对系统造成较大压力${NC}"
echo -n "继续? (y/N): "
read -t 10 CONTINUE

if [ "$CONTINUE" = "y" ] || [ "$CONTINUE" = "Y" ]; then
    echo -e ""
    run_concurrent_test 1000 5000 "极限并发测试 (1000并发)"
else
    echo -e "${YELLOW}跳过极限测试${NC}\n"
fi

# 6. 汇总报告
echo -e "${YELLOW}5. 性能测试汇总报告${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}\n"

echo -e "${CYAN}测试结果对比表:${NC}\n"

printf "${BLUE}%-12s %-8s %-8s %-10s %-10s %-10s${NC}\n" \
    "并发数" "TPS" "成功率" "平均时间" "P95" "P99"
echo -e "${BLUE}────────────────────────────────────────────────────────${NC}"

tail -n +2 /tmp/perf_summary.csv | while IFS=, read -r concurrency total tps success_rate avg p95 p99; do
    # 根据成功率设置颜色
    if [ $success_rate -ge 99 ]; then
        COLOR=$GREEN
    elif [ $success_rate -ge 95 ]; then
        COLOR=$YELLOW
    else
        COLOR=$RED
    fi

    printf "${COLOR}%-12s %-8s %-8s%% %-10sms %-10sms %-10sms${NC}\n" \
        "$concurrency" "$tps" "$success_rate" "$avg" "$p95" "$p99"
done

echo -e "${BLUE}────────────────────────────────────────────────────────${NC}\n"

# 7. 资源使用情况
echo -e "${YELLOW}6. 系统资源使用情况${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}\n"

echo -e "${CYAN}Docker容器资源使用:${NC}\n"

docker stats --no-stream --format \
    "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" \
    gateway-service user-service film-service ticket-service 2>/dev/null

echo -e "\n"

# 8. 结论和建议
echo -e "${YELLOW}7. 测试结论与建议${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}\n"

# 读取第一个和最后一个测试结果进行对比
FIRST_LINE=$(sed -n '2p' /tmp/perf_summary.csv)
LAST_LINE=$(tail -n 1 /tmp/perf_summary.csv)

FIRST_SUCCESS=$(echo $FIRST_LINE | cut -d',' -f4)
LAST_SUCCESS=$(echo $LAST_LINE | cut -d',' -f4)
LAST_CONCURRENCY=$(echo $LAST_LINE | cut -d',' -f1)

if [ $LAST_SUCCESS -ge 95 ]; then
    echo -e "${GREEN}✓✓✓ 系统性能优秀！${NC}"
    echo -e "  在${LAST_CONCURRENCY}并发下仍保持${LAST_SUCCESS}%成功率"
    echo -e "  说明: 系统具有良好的并发处理能力"
elif [ $LAST_SUCCESS -ge 90 ]; then
    echo -e "${YELLOW}⚠ 系统性能良好，但有优化空间${NC}"
    echo -e "  高并发下成功率降至${LAST_SUCCESS}%"
    echo -e "  建议:"
    echo -e "    - 检查数据库连接池配置"
    echo -e "    - 优化慢查询"
    echo -e "    - 增加服务实例数量"
elif [ $LAST_SUCCESS -ge 80 ]; then
    echo -e "${YELLOW}⚠ 系统在高并发下表现欠佳${NC}"
    echo -e "  成功率: ${LAST_SUCCESS}%"
    echo -e "  建议:"
    echo -e "    - 优先优化性能瓶颈"
    echo -e "    - 增加缓存使用"
    echo -e "    - 考虑水平扩展"
else
    echo -e "${RED}✗ 系统需要优化！${NC}"
    echo -e "  成功率过低: ${LAST_SUCCESS}%"
    echo -e "  紧急建议:"
    echo -e "    - 检查系统日志和错误"
    echo -e "    - 增加服务器资源"
    echo -e "    - 优化代码和数据库"
fi

echo -e "\n${CYAN}性能优化建议:${NC}"
echo -e "  1. 查看详细日志: ${YELLOW}docker-compose logs -f gateway-service${NC}"
echo -e "  2. 监控指标: ${YELLOW}http://localhost:9090${NC} (Prometheus)"
echo -e "  3. 可视化: ${YELLOW}http://localhost:3000${NC} (Grafana)"
echo -e "  4. 数据库优化: 检查慢查询日志"
echo -e "  5. 缓存策略: 增加Redis缓存命中率"

echo -e "${BLUE}════════════════════════════════════════${NC}\n"

# 清理
rm -f /tmp/perf_summary.csv

echo -e "${GREEN}性能测试完成！${NC}\n"
