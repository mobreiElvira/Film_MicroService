#!/bin/bash

# Prometheus + Grafana 监控测试脚本

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

PROMETHEUS_URL="http://localhost:9090"
GRAFANA_URL="http://localhost:3000"
BASE_URL="http://localhost:8080/api"

echo -e "${CYAN}═══ Prometheus + Grafana 监控测试 ═══${NC}\n"

TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

test_pass() {
    PASSED_TESTS=$((PASSED_TESTS + 1))
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    echo -e "${GREEN}✓ PASS${NC} - $1"
}

test_fail() {
    FAILED_TESTS=$((FAILED_TESTS + 1))
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    echo -e "${RED}✗ FAIL${NC} - $1"
}

# 1. 测试Prometheus健康状态
echo -e "${YELLOW}[1/8] Prometheus健康检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null "${PROMETHEUS_URL}/-/healthy")

if [ "$HTTP_CODE" = "200" ]; then
    test_pass "Prometheus服务运行正常"
else
    test_fail "Prometheus服务异常 (HTTP $HTTP_CODE)"
fi
echo ""

# 2. 测试Prometheus配置
echo -e "${YELLOW}[2/8] Prometheus配置检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

CONFIG=$(curl -s "${PROMETHEUS_URL}/api/v1/status/config" | jq -r '.status')

if [ "$CONFIG" = "success" ]; then
    test_pass "Prometheus配置加载成功"
else
    test_fail "Prometheus配置加载失败"
fi
echo ""

# 3. 测试服务发现
echo -e "${YELLOW}[3/8] 服务发现检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

TARGETS=$(curl -s "${PROMETHEUS_URL}/api/v1/targets" | jq -r '.data.activeTargets | length')

if [ "$TARGETS" -gt 0 ]; then
    test_pass "发现 $TARGETS 个监控目标"

    # 显示具体目标
    echo -e "\n  ${CYAN}活跃目标:${NC}"
    curl -s "${PROMETHEUS_URL}/api/v1/targets" | \
        jq -r '.data.activeTargets[] | "  - \(.labels.job) (\(.health))"' | head -10
else
    test_fail "未发现任何监控目标"
fi
echo ""

# 4. 生成一些流量用于监控
echo -e "${YELLOW}[4/8] 生成测试流量${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

# 登录获取Token
LOGIN_RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "admin",
        "password": "admin123"
    }')

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.data.token')

if [ -n "$TOKEN" ] && [ "$TOKEN" != "null" ]; then
    echo -e "  ${CYAN}发送20个请求生成监控数据...${NC}"

    for i in {1..20}; do
        curl -s -H "Authorization: Bearer $TOKEN" \
            "${BASE_URL}/user/sysUser/instance" > /dev/null
        echo -ne "\r  进度: ${CYAN}$i/20${NC}"
    done
    echo ""

    test_pass "测试流量生成完成"
    echo -e "  ${YELLOW}等待5秒让Prometheus采集数据...${NC}"
    sleep 5
else
    test_fail "无法生成测试流量（登录失败）"
fi
echo ""

# 5. 查询HTTP请求指标
echo -e "${YELLOW}[5/8] 查询HTTP请求指标${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

# 查询最近1分钟的HTTP请求数
QUERY="sum(rate(http_server_requests_seconds_count[1m]))"
RESULT=$(curl -s -G --data-urlencode "query=$QUERY" \
    "${PROMETHEUS_URL}/api/v1/query" | jq -r '.status')

if [ "$RESULT" = "success" ]; then
    test_pass "成功查询HTTP请求指标"

    # 显示指标值
    VALUE=$(curl -s -G --data-urlencode "query=$QUERY" \
        "${PROMETHEUS_URL}/api/v1/query" | jq -r '.data.result[0].value[1]')

    if [ -n "$VALUE" ] && [ "$VALUE" != "null" ]; then
        echo -e "  ${CYAN}最近1分钟请求速率: ${VALUE} req/s${NC}"
    fi
else
    test_fail "查询HTTP请求指标失败"
fi
echo ""

# 6. 查询JVM内存指标
echo -e "${YELLOW}[6/8] 查询JVM内存指标${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

QUERY="jvm_memory_used_bytes"
RESULT=$(curl -s -G --data-urlencode "query=$QUERY" \
    "${PROMETHEUS_URL}/api/v1/query" | jq -r '.status')

if [ "$RESULT" = "success" ]; then
    test_pass "成功查询JVM内存指标"

    # 显示各服务内存使用
    echo -e "\n  ${CYAN}服务内存使用:${NC}"
    curl -s -G --data-urlencode "query=$QUERY" \
        "${PROMETHEUS_URL}/api/v1/query" | \
        jq -r '.data.result[] | select(.metric.area=="heap") |
        "  - \(.metric.application): \((.value[1] | tonumber / 1048576 | floor))MB"' | \
        head -5
else
    test_fail "查询JVM内存指标失败"
fi
echo ""

# 7. 测试Grafana健康状态
echo -e "${YELLOW}[7/8] Grafana健康检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null "${GRAFANA_URL}/api/health")

if [ "$HTTP_CODE" = "200" ]; then
    test_pass "Grafana服务运行正常"
    echo -e "  ${CYAN}访问地址: ${GRAFANA_URL}${NC}"
    echo -e "  ${CYAN}用户名: admin${NC}"
    echo -e "  ${CYAN}密码: admin123${NC}"
else
    test_fail "Grafana服务异常 (HTTP $HTTP_CODE)"
fi
echo ""

# 8. 测试Grafana数据源
echo -e "${YELLOW}[8/8] Grafana数据源检查${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

# 使用admin:admin123登录
DATASOURCES=$(curl -s -u admin:admin123 "${GRAFANA_URL}/api/datasources" | jq -r 'length')

if [ "$DATASOURCES" -gt 0 ]; then
    test_pass "Grafana已配置 $DATASOURCES 个数据源"

    # 显示数据源
    echo -e "\n  ${CYAN}数据源列表:${NC}"
    curl -s -u admin:admin123 "${GRAFANA_URL}/api/datasources" | \
        jq -r '.[] | "  - \(.name) (\(.type))"'
else
    test_fail "Grafana未配置数据源"
fi
echo ""

# 测试结果汇总
echo -e "${YELLOW}═══ 测试结果 ═══${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  总测试数: ${CYAN}$TOTAL_TESTS${NC}"
echo -e "  ${GREEN}通过: $PASSED_TESTS${NC}"
echo -e "  ${RED}失败: $FAILED_TESTS${NC}"

SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
echo -e "  成功率: ${CYAN}${SUCCESS_RATE}%${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "${GREEN}✓✓✓ 监控系统工作正常！${NC}"
    echo -e "  - Prometheus: ${GREEN}正常${NC} (v2.54.1)"
    echo -e "  - Grafana: ${GREEN}正常${NC} (v11.2.2)"
    echo -e "  - 指标采集: ${GREEN}正常${NC}"
    echo -e "  - 数据可视化: ${GREEN}可用${NC}"
elif [ $SUCCESS_RATE -ge 75 ]; then
    echo -e "${YELLOW}⚠ 监控系统基本正常，但有部分问题${NC}"
else
    echo -e "${RED}✗ 监控系统存在问题，需要检查${NC}"
fi

echo -e "\n${CYAN}常用监控指标:${NC}"
echo -e "  ${YELLOW}HTTP请求:${NC}"
echo -e "    - http_server_requests_seconds_count"
echo -e "    - http_server_requests_seconds_sum"
echo -e "  ${YELLOW}JVM:${NC}"
echo -e "    - jvm_memory_used_bytes"
echo -e "    - jvm_threads_live_threads"
echo -e "  ${YELLOW}系统:${NC}"
echo -e "    - system_cpu_usage"
echo -e "    - process_uptime_seconds"

echo -e "\n${CYAN}访问监控面板:${NC}"
echo -e "  Prometheus: ${YELLOW}${PROMETHEUS_URL}${NC}"
echo -e "  Grafana:    ${YELLOW}${GRAFANA_URL}${NC}"

echo -e "\n${CYAN}查询示例:${NC}"
echo -e "  ${YELLOW}# 查询最近5分钟的请求速率${NC}"
echo -e "  ${BLUE}curl '${PROMETHEUS_URL}/api/v1/query?query=rate(http_server_requests_seconds_count[5m])'${NC}\n"
