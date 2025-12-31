#!/bin/bash

# 熔断降级测试脚本
# 测试 CircuitBreaker + Fallback 机制

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

BASE_URL="http://localhost:8080/api"

echo -e "${CYAN}═══ 熔断降级测试 ═══${NC}\n"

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

# 2. 基线测试
echo -e "${YELLOW}[2/4] 基线测试...${NC}"

BASELINE_SUCCESS=0
BASELINE_RESPONSE=$(curl -s -H "Authorization: Bearer $TOKEN" \
    "${BASE_URL}/user/sysUser/instance")

BASELINE_MSG=$(echo "$BASELINE_RESPONSE" | jq -r '.msg' 2>/dev/null)

for i in {1..5}; do
    RESPONSE=$(curl -s -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance")

    CODE=$(echo "$RESPONSE" | jq -r '.code' 2>/dev/null)

    if [ "$CODE" = "200" ]; then
        BASELINE_SUCCESS=$((BASELINE_SUCCESS + 1))
    fi
    sleep 0.2
done

echo -e "基线: ${GREEN}$BASELINE_SUCCESS/5${NC} 成功"

# 3. 停止所有实例
echo -e "\n${MAGENTA}>>> 停止所有 user-service 实例${NC}"
docker stop user-service user-service-2 user-service-3 > /dev/null 2>&1

echo -e "${YELLOW}等待30秒让Nacos检测到服务下线...${NC}"
for i in {30..1}; do
    echo -ne "\r剩余 ${CYAN}$i${NC} 秒... "
    sleep 1
done
echo ""

# 确认Nacos状态
NACOS_CHECK=$(curl -s "http://localhost:8848/nacos/v1/ns/instance/list?serviceName=user-service" 2>/dev/null)
INSTANCE_COUNT=$(echo "$NACOS_CHECK" | jq -r '.hosts | length' 2>/dev/null)
echo -e "Nacos中实例数: ${CYAN}${INSTANCE_COUNT:-0}${NC}\n"

# 4. 熔断降级测试
echo -e "${YELLOW}[3/4] 熔断降级测试（50个请求）${NC}"

REAL_SUCCESS=0      # 真实成功（服务正常响应）
FALLBACK_SUCCESS=0  # 熔断降级成功
ERROR_OTHER=0       # 其他错误

for i in {1..50}; do
    RESPONSE=$(curl -s --max-time 2 \
        -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance" 2>/dev/null)

    # 解析响应
    RESP_CODE=$(echo "$RESPONSE" | jq -r '.code' 2>/dev/null)
    RESP_MSG=$(echo "$RESPONSE" | jq -r '.msg' 2>/dev/null)
    RESP_DATA=$(echo "$RESPONSE" | jq -r '.data' 2>/dev/null)

    # 判断响应类型
    if [ "$RESP_CODE" = "200" ] && [ "$RESP_MSG" = "$BASELINE_MSG" ]; then
        # 真实成功：code=200 且 msg与基线相同
        REAL_SUCCESS=$((REAL_SUCCESS + 1))
        echo -ne "${GREEN}.${NC}"
    elif echo "$RESP_MSG" | grep -q "暂时不可用\|稍后再试\|熔断\|降级"; then
        # Fallback降级：消息包含降级关键字
        FALLBACK_SUCCESS=$((FALLBACK_SUCCESS + 1))
        echo -ne "${YELLOW}F${NC}"  # F = Fallback
    elif [ -z "$RESPONSE" ] || [ "$RESPONSE" = "null" ]; then
        # 无响应或空响应
        ERROR_OTHER=$((ERROR_OTHER + 1))
        echo -ne "${RED}X${NC}"
    else
        # 其他类型响应
        ERROR_OTHER=$((ERROR_OTHER + 1))
        echo -ne "${YELLOW}?${NC}"
    fi

    if [ $((i % 10)) -eq 0 ]; then
        echo -ne " "
    fi

    sleep 0.1
done

echo -e "\n结果: ${GREEN}${REAL_SUCCESS}${NC} 真实成功, ${YELLOW}${FALLBACK_SUCCESS}${NC} 熔断降级, ${RED}${ERROR_OTHER}${NC} 其他错误"

# 显示降级响应示例
if [ $FALLBACK_SUCCESS -gt 0 ]; then
    echo -e "\n${CYAN}熔断降级响应示例:${NC}"
    SAMPLE=$(curl -s -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance" 2>/dev/null)
    echo "$SAMPLE" | jq '.'
fi

# 5. 恢复服务
echo -e "\n${MAGENTA}>>> 恢复所有服务实例${NC}"
docker start user-service user-service-2 user-service-3 > /dev/null 2>&1

echo -e "${YELLOW}等待20秒让服务启动...${NC}"
for i in {20..1}; do
    echo -ne "\r剩余 ${CYAN}$i${NC} 秒... "
    sleep 1
done
echo ""

echo -e "${YELLOW}[4/4] 恢复测试...${NC}"

RECOVERY_SUCCESS=0
for i in {1..10}; do
    RESPONSE=$(curl -s -H "Authorization: Bearer $TOKEN" \
        "${BASE_URL}/user/sysUser/instance" 2>/dev/null)

    CODE=$(echo "$RESPONSE" | jq -r '.code' 2>/dev/null)

    if [ "$CODE" = "200" ]; then
        RECOVERY_SUCCESS=$((RECOVERY_SUCCESS + 1))
    fi
    sleep 0.5
done

echo -e "恢复: ${GREEN}$RECOVERY_SUCCESS/10${NC} 成功"

# 6. 测试结论
echo -e "\n${YELLOW}═══ 测试结论 ═══${NC}"

if [ $FALLBACK_SUCCESS -gt 40 ]; then
    echo -e "${GREEN}✓✓✓ 熔断降级机制工作正常！${NC}"
    echo -e "  - 熔断降级: ${YELLOW}${FALLBACK_SUCCESS}${NC}/50"
    echo -e "  - 工作流程:"
    echo -e "    ${CYAN}1.${NC} 服务不可用（实例停止）"
    echo -e "    ${CYAN}2.${NC} Nacos检测到服务下线"
    echo -e "    ${CYAN}3.${NC} Gateway调用失败"
    echo -e "    ${CYAN}4.${NC} 熔断器检测到失败率超过阈值(50%)"
    echo -e "    ${CYAN}5.${NC} 熔断器打开，触发Fallback"
    echo -e "    ${CYAN}6.${NC} 返回降级响应: ${YELLOW}\"服务暂时不可用\"${NC}"
    echo -e "\n  ${GREEN}✓${NC} 配置: Resilience4j CircuitBreaker + FallbackController"
elif [ $FALLBACK_SUCCESS -gt 20 ]; then
    echo -e "${YELLOW}⚠ 熔断降级部分生效${NC}"
    echo -e "  - 降级次数: ${FALLBACK_SUCCESS}/50"
    echo -e "  - 可能原因: Nacos服务发现延迟"
elif [ $REAL_SUCCESS -gt 40 ]; then
    echo -e "${YELLOW}⚠ 服务仍可用（未触发熔断）${NC}"
    echo -e "  - 成功率: $((REAL_SUCCESS * 100 / 50))%"
    echo -e "  - 原因: Nacos延迟，服务实例未及时下线"
    echo -e "  - 建议: 增加等待时间或检查Nacos配置"
else
    echo -e "${YELLOW}? 测试结果不确定${NC}"
    echo -e "  - 真实成功: ${REAL_SUCCESS}"
    echo -e "  - 熔断降级: ${FALLBACK_SUCCESS}"
    echo -e "  - 其他错误: ${ERROR_OTHER}"
fi

if [ $RECOVERY_SUCCESS -ge 8 ]; then
    echo -e "\n${GREEN}✓ 服务恢复正常${NC}"
fi

echo -e "\n${CYAN}提示: ${GREEN}.${NC}=成功 ${YELLOW}F${NC}=熔断降级 ${RED}X${NC}=错误${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

echo -e "${CYAN}相关配置文件:${NC}"
echo -e "  - application.yml (熔断配置)"
echo -e "  - FallbackController.java (降级处理)"
echo -e "\n${CYAN}查看日志:${NC}"
echo -e "  ${YELLOW}docker logs gateway-service | grep -i 'fallback\|熔断\|降级'${NC}\n"
