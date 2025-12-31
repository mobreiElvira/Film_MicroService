#!/bin/bash

# 高级重试测试脚本 - 主动模拟故障场景

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

BASE_URL="http://localhost:8080/api"

echo -e "${CYAN}═══ 重试机制测试（故障模拟）═══${NC}\n"

# 1. 登录
echo -e "${YELLOW}[1/4] 登录...${NC}"

LOGIN_RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "admin",
        "password": "admin123"
    }')

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.data.token')

if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
    echo -e "${RED}✗ 登录失败${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 登录成功${NC}"

# 2. 检查当前服务状态
echo -e "${YELLOW}[2/4] 检查服务实例...${NC}"

USER_SERVICE_COUNT=$(docker ps --filter "name=user-service" --filter "status=running" | grep -c "user-service")
echo -e "User Service 实例数: ${CYAN}${USER_SERVICE_COUNT}${NC}"

# 3. 正常基线测试
echo -e "${YELLOW}[3/4] 基线测试...${NC}"

BASELINE_SUCCESS=0
BASELINE_TOTAL_TIME=0

for i in {1..10}; do
    START=$(date +%s%N)
    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance")
    END=$(date +%s%N)

    DURATION=$(( (END - START) / 1000000 ))
    BASELINE_TOTAL_TIME=$((BASELINE_TOTAL_TIME + DURATION))

    if [ "$HTTP_CODE" = "200" ]; then
        BASELINE_SUCCESS=$((BASELINE_SUCCESS + 1))
    fi
done

BASELINE_AVG=$((BASELINE_TOTAL_TIME / 10))
echo -e "基线: ${GREEN}${BASELINE_SUCCESS}/10${NC} 成功, 平均 ${CYAN}${BASELINE_AVG}ms${NC}"


# 4. 模拟故障场景
echo -e "\n${MAGENTA}>>> 停止 user-service-2（模拟故障）${NC}"

if [ $USER_SERVICE_COUNT -lt 2 ]; then
    echo -e "${RED}警告: 实例少于2个，无法测试重试${NC}"
    exit 0
fi

docker stop user-service-2 > /dev/null 2>&1
sleep 5

# 5. 故障场景下的请求测试
echo -e "${YELLOW}[4/4] 故障测试（30个请求）${NC}"

FAILURE_SUCCESS=0
FAILURE_FAIL=0
FAILURE_SLOW=0
FAILURE_TOTAL_TIME=0

for i in {1..30}; do
    START=$(date +%s%N)

    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
        --max-time 10 \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance" 2>/dev/null)

    END=$(date +%s%N)
    DURATION=$(( (END - START) / 1000000 ))
    FAILURE_TOTAL_TIME=$((FAILURE_TOTAL_TIME + DURATION))

    # 判断是否发生重试（响应时间明显增加）
    if [ "$HTTP_CODE" = "200" ]; then
        FAILURE_SUCCESS=$((FAILURE_SUCCESS + 1))

        if [ $DURATION -gt $((BASELINE_AVG * 3)) ]; then
            FAILURE_SLOW=$((FAILURE_SLOW + 1))
            echo -ne "${MAGENTA}R${NC}"  # 可能重试了
        else
            echo -ne "${GREEN}.${NC}"
        fi
    else
        FAILURE_FAIL=$((FAILURE_FAIL + 1))
        echo -ne "${RED}X${NC}"
    fi

    if [ $((i % 10)) -eq 0 ]; then
        echo -ne " "
    fi

    sleep 0.1
done

FAILURE_AVG=$((FAILURE_TOTAL_TIME / 30))

echo -e "\n故障: ${GREEN}${FAILURE_SUCCESS}/30${NC} 成功, ${RED}${FAILURE_FAIL}${NC} 失败, ${MAGENTA}${FAILURE_SLOW}${NC} 慢响应, 平均 ${CYAN}${FAILURE_AVG}ms${NC} (${CYAN}+$((FAILURE_AVG - BASELINE_AVG))ms${NC})"

# 6. 查看重试日志
echo -e "\n${CYAN}重试日志:${NC}"

RETRY_LOGS=$(docker-compose logs --tail=50 gateway-service 2>/dev/null | grep -i "retry\|attempt" | tail -5)

if [ -n "$RETRY_LOGS" ]; then
    echo "$RETRY_LOGS" | head -3
else
    echo -e "${YELLOW}未找到明显的重试日志（可能在底层自动处理）${NC}"
fi

# 7. 恢复服务
echo -e "\n${MAGENTA}>>> 恢复 user-service-2${NC}"
docker start user-service-2 > /dev/null 2>&1
sleep 10

RECOVERY_SUCCESS=0
RECOVERY_TOTAL_TIME=0

for i in {1..10}; do
    START=$(date +%s%N)
    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance")
    END=$(date +%s%N)

    DURATION=$(( (END - START) / 1000000 ))
    RECOVERY_TOTAL_TIME=$((RECOVERY_TOTAL_TIME + DURATION))

    if [ "$HTTP_CODE" = "200" ]; then
        RECOVERY_SUCCESS=$((RECOVERY_SUCCESS + 1))
    fi
done

RECOVERY_AVG=$((RECOVERY_TOTAL_TIME / 10))

echo -e "恢复: ${GREEN}${RECOVERY_SUCCESS}/10${NC} 成功, 平均 ${CYAN}${RECOVERY_AVG}ms${NC}"


# 9. 测试结论
echo -e "\n${YELLOW}═══ 测试结论 ═══${NC}"

# 判断重试机制
if [ $FAILURE_SUCCESS -gt 20 ] && [ $FAILURE_AVG -gt $((BASELINE_AVG * 2)) ]; then
    echo -e "${GREEN}✓ 重试机制工作正常${NC}"
    echo -e "  - 故障下成功率: ${FAILURE_SUCCESS}/30 ($((FAILURE_SUCCESS * 100 / 30))%)"
    echo -e "  - 响应时间增加: ${BASELINE_AVG}ms → ${FAILURE_AVG}ms (${CYAN}x$((FAILURE_AVG / BASELINE_AVG))${NC})"
    echo -e "  - 慢响应次数: ${MAGENTA}${FAILURE_SLOW}${NC} (发生重试)"
elif [ $FAILURE_SUCCESS -gt 15 ]; then
    echo -e "${YELLOW}⚠ 重试可能在工作${NC} (成功率: $((FAILURE_SUCCESS * 100 / 30))%)"
elif [ $FAILURE_FAIL -gt 20 ]; then
    echo -e "${RED}✗ 重试可能未生效${NC} (失败率: $((FAILURE_FAIL * 100 / 30))%)"
else
    echo -e "${YELLOW}? 结果不确定${NC}"
fi

echo -e "\n${CYAN}提示: ${GREEN}.${NC}=正常 ${MAGENTA}R${NC}=重试 ${RED}X${NC}=失败${NC}\n"
