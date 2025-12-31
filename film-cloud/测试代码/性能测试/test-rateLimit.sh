#!/bin/bash

# 带Token的限流测试脚本

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

BASE_URL="http://localhost:8080/api"

echo -e "${CYAN}带Token的限流测试${NC}\n"

# 1. 登录获取Token
echo -e "${YELLOW}1. 登录获取Token${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

LOGIN_RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "admin",
        "password": "admin123"
    }')

echo "登录响应:"
echo "$LOGIN_RESPONSE" | jq '.'

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.data.token')

if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
    echo -e "${RED}✗ 登录失败，无法获取Token${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Token获取成功${NC}"
echo -e "Token: ${CYAN}${TOKEN:0:50}...${NC}\n"

# 2. 清空Redis
echo -e "${YELLOW}2. 清空Redis${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"
docker exec redis redis-cli FLUSHALL
echo -e "${GREEN}✓ Redis已清空${NC}\n"

# 3. 使用Token快速发送30个请求
echo -e "${YELLOW}3. 带Token快速发送30个请求${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

SUCCESS=0
RATE_LIMITED=0
UNAUTHORIZED=0
OTHER=0

echo -e "${CYAN}发送到: /api/user/sysUser/instance${NC}"
echo -e "每隔0.05秒一个请求\n"

for i in {1..30}; do
    HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance")

    if [ "$HTTP_CODE" = "200" ]; then
        SUCCESS=$((SUCCESS + 1))
        echo -ne "${GREEN}.${NC}"
    elif [ "$HTTP_CODE" = "429" ]; then
        RATE_LIMITED=$((RATE_LIMITED + 1))
        echo -ne "${RED}X${NC}"
    elif [ "$HTTP_CODE" = "401" ]; then
        UNAUTHORIZED=$((UNAUTHORIZED + 1))
        echo -ne "${YELLOW}U${NC}"
    else
        OTHER=$((OTHER + 1))
        echo -ne "${YELLOW}?${NC}"
    fi

    # 每5个请求检查Redis
    if [ $((i % 10)) -eq 0 ]; then
        KEYS_COUNT=$(docker exec redis redis-cli KEYS "*rate*" 2>/dev/null | wc -l)
        echo -ne " ${BLUE}[请求$i, Redis限流keys:$KEYS_COUNT]${NC} "
    fi

    sleep 0.05
done

echo -e "\n"

# 4. 显示统计
echo -e "${YELLOW}4. 统计结果${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo -e "  ${GREEN}成功 (200): $SUCCESS${NC}"
echo -e "  ${RED}限流 (429): $RATE_LIMITED${NC}"
echo -e "  ${YELLOW}未授权 (401): $UNAUTHORIZED${NC}"
echo -e "  ${YELLOW}其他: $OTHER${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}\n"

# 5. 检查Redis中的限流key
echo -e "${YELLOW}5. 检查Redis中的限流数据${NC}"
echo -e "${BLUE}────────────────────────────────────────${NC}"

echo -e "${CYAN}所有包含'rate'的keys:${NC}"
RATE_KEYS=$(docker exec redis redis-cli KEYS "*rate*")

if [ -z "$RATE_KEYS" ]; then
    echo -e "${RED}✗ 没有限流相关的key${NC}"
else
    echo "$RATE_KEYS"

    echo -e "\n${CYAN}Key详情:${NC}"
    echo "$RATE_KEYS" | while read key; do
        if [ -n "$key" ]; then
            VALUE=$(docker exec redis redis-cli GET "$key" 2>/dev/null)
            TTL=$(docker exec redis redis-cli TTL "$key" 2>/dev/null)
            echo -e "  $key"
            echo -e "    值: ${CYAN}$VALUE${NC}"
            echo -e "    TTL: ${TTL}秒"
        fi
    done
fi

echo -e "\n${CYAN}所有Redis keys:${NC}"
docker exec redis redis-cli KEYS "*"

# 6. 结论
echo -e "\n${YELLOW}6. 测试结论${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}"

if [ $RATE_LIMITED -gt 0 ]; then
    echo -e "${GREEN}✓✓✓ 限流功能正常！${NC}"
    echo -e "  成功触发限流 $RATE_LIMITED 次"
    echo -e "  限流配置: 10次/秒，容量20"
elif [ -n "$RATE_KEYS" ]; then
    echo -e "${YELLOW}⚠ Redis有限流key，但未触发429${NC}"
    echo -e "  可能原因:"
    echo -e "    1. 限流配置太宽松（10次/秒，容量20）"
    echo -e "    2. 请求速度不够快（每次间隔0.05秒）"
    echo -e "  建议:"
    echo -e "    - 修改配置降低限流阈值"
    echo -e "    - 或者发送更多请求"
elif [ $SUCCESS -gt 0 ]; then
    echo -e "${RED}✗ 限流未生效${NC}"
    echo -e "  请求成功但Redis无限流key"
    echo -e "  RequestRateLimiter过滤器可能未执行"
else
    echo -e "${RED}✗ 测试异常${NC}"
    echo -e "  大部分请求失败"
fi

echo -e "${BLUE}════════════════════════════════════════${NC}\n"

# 7. 额外测试：更快的请求速度
if [ $RATE_LIMITED -eq 0 ] && [ -n "$RATE_KEYS" ]; then
    echo -e "${YELLOW}7. 额外测试：更快速度（100个请求，无延迟）${NC}"
    echo -e "${BLUE}────────────────────────────────────────${NC}"

    FAST_SUCCESS=0
    FAST_LIMITED=0

    for i in {1..100}; do
        HTTP_CODE=$(curl -s -w "%{http_code}" -o /dev/null \
            -H "Authorization: Bearer $TOKEN" \
            "${BASE_URL}/user/sysUser/instance" 2>/dev/null)

        if [ "$HTTP_CODE" = "200" ]; then
            FAST_SUCCESS=$((FAST_SUCCESS + 1))
            echo -ne "${GREEN}.${NC}"
        elif [ "$HTTP_CODE" = "429" ]; then
            FAST_LIMITED=$((FAST_LIMITED + 1))
            echo -ne "${RED}X${NC}"
        fi

        if [ $((i % 20)) -eq 0 ]; then
            echo -ne " ${BLUE}[$i]${NC} "
        fi
    done

    echo -e "\n"
    echo -e "快速测试结果:"
    echo -e "  ${GREEN}成功: $FAST_SUCCESS${NC}"
    echo -e "  ${RED}限流: $FAST_LIMITED${NC}"

    if [ $FAST_LIMITED -gt 0 ]; then
        echo -e "${GREEN}✓ 高速请求下触发了限流！${NC}"
    fi
fi

echo ""
