#!/bin/bash

# 负载均衡测试脚本
# 测试流程：管理员登录 -> 10次创建电影 -> 注册用户 -> 登录用户 -> 10次购票
#
# 测试目标：
# - Film-Service: 3个实例负载均衡（8082, 8087, 8088）
# - User-Service: 3个实例负载均衡（8081, 8085, 8086）

GATEWAY_URL="http://localhost:8080"
LOG_FILE="logs/load-balance-test-$(date +%Y%m%d_%H%M%S).log"

# 创建日志目录
mkdir -p logs

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}[$(date '+%Y-%m-%d %H:%M:%S')] ERROR:${NC} $1" | tee -a "$LOG_FILE"
}

log_info() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')] INFO:${NC} $1" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')] SUCCESS:${NC} $1" | tee -a "$LOG_FILE"
}

# 统计变量
declare -A USER_SERVICE_COUNT
declare -A FILM_SERVICE_COUNT
TIMESTAMP=$(date +%s)

echo ""
log "=========================================="
log "负载均衡测试开始"
log "=========================================="
echo ""

# ========== 步骤1: 管理员登录 ==========
log "步骤1: 管理员登录"
ADMIN_RESPONSE=$(curl -s -X POST "$GATEWAY_URL/api/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{"userName":"admin","password":"admin123"}')

ADMIN_TOKEN=$(echo $ADMIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$ADMIN_TOKEN" ]; then
    log_error "管理员登录失败"
    echo "$ADMIN_RESPONSE" | tee -a "$LOG_FILE"
    exit 1
fi

log_success "管理员登录成功"
log_info "Token: ${ADMIN_TOKEN:0:50}..."
echo ""

# ========== 步骤2: 10次创建电影（测试film-service负载均衡） ==========
log "步骤2: 创建10部电影（测试film-service负载均衡）"
echo ""

for i in {1..10}
do
    log_info "[电影 $i/10] 创建电影: 测试电影$i"

    RESPONSE=$(curl -s -X POST "$GATEWAY_URL/api/film/sysMovie" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -d "{
            \"movieName\": \"测试电影$i-$TIMESTAMP\",
            \"director\": \"导演$i\",
            \"actors\": \"演员$i\",
            \"description\": \"负载均衡测试电影$i\",
            \"duration\": 120,
            \"releaseDate\": \"2025-01-01\",
            \"poster\": \"http://example.com/poster$i.jpg\",
            \"rating\": 8.5,
            \"categoryId\": 1,
            \"status\": 1
        }")

    echo "$RESPONSE" >> "$LOG_FILE"

    # 检查响应
    if echo "$RESPONSE" | grep -q '"code":200'; then
        log_success "电影创建成功"
    else
        log_error "电影创建失败: $RESPONSE"
    fi

    sleep 0.5
done

echo ""
log "=========================================="
echo ""

# ========== 步骤3: 注册用户 ==========
log "步骤3: 注册测试用户"

REGISTER_RESPONSE=$(curl -s -X POST "$GATEWAY_URL/api/user/sysUser/register" \
    -H "Content-Type: application/json" \
    -d "{
        \"userName\": \"testuser$TIMESTAMP\",
        \"password\": \"Pass123456\",
        \"email\": \"testuser$TIMESTAMP@example.com\",
        \"phoneNumber\": \"13900000000\"
    }")

if echo "$REGISTER_RESPONSE" | grep -q '"code":200'; then
    USER_ID=$(echo $REGISTER_RESPONSE | grep -o '"userId":[0-9]*' | cut -d':' -f2)
    log_success "用户注册成功, userId: $USER_ID"
else
    log_error "用户注册失败"
    echo "$REGISTER_RESPONSE" | tee -a "$LOG_FILE"
    exit 1
fi

echo ""

# ========== 步骤4: 用户登录 ==========
log "步骤4: 用户登录"

LOGIN_RESPONSE=$(curl -s -X POST "$GATEWAY_URL/api/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d "{
        \"userName\": \"testuser$TIMESTAMP\",
        \"password\": \"Pass123456\"
    }")

USER_TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$USER_TOKEN" ]; then
    log_error "用户登录失败"
    echo "$LOGIN_RESPONSE" | tee -a "$LOG_FILE"
    exit 1
fi

log_success "用户登录成功"
log_info "Token: ${USER_TOKEN:0:50}..."
echo ""

# ========== 步骤5: 10次购票（测试ticket-service和间接测试user-service） ==========
log "步骤5: 购买10张电影票"
echo ""

for i in {1..10}
do
    log_info "[购票 $i/10] 购买座位: $i-1,$i-2"

    RESPONSE=$(curl -s -X POST "$GATEWAY_URL/api/ticket/sysBill" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $USER_TOKEN" \
        -d "{
            \"sysBill\": {
                \"userId\": $USER_ID,
                \"sessionId\": 1,
                \"seats\": \"$i-1,$i-2\"
            },
            \"sessionSeats\": \"\"
        }")

    echo "$RESPONSE" >> "$LOG_FILE"

    # 检查响应
    if echo "$RESPONSE" | grep -q '"code":200'; then
        log_success "购票成功"
    else
        log_error "购票失败: $RESPONSE"
    fi

    sleep 0.5
done

echo ""
log "=========================================="
log "所有测试完成"
log "=========================================="
echo ""

# ========== 查看Docker日志并统计负载均衡 ==========
log "正在统计负载均衡分布..."
echo ""

# 统计film-service负载均衡（从日志中提取）
log "${YELLOW}Film-Service 负载均衡统计:${NC}"
echo ""

for container in film-service film-service-2 film-service-3
do
    count=$(docker logs $container 2>&1 | grep "创建电影成功.*服务端口" | grep -c "测试电影.*-$TIMESTAMP" 2>/dev/null || echo "0")
    port=$(docker port $container 8082 2>/dev/null | cut -d':' -f2)

    if [ ! -z "$port" ]; then
        FILM_SERVICE_COUNT[$port]=$count
        log_info "$container (端口 $port): $count 次请求"
    fi
done

echo ""

# 统计user-service负载均衡（注册和登录）
log "${YELLOW}User-Service 负载均衡统计:${NC}"
echo ""

for container in user-service user-service-2 user-service-3
do
    if docker ps --format '{{.Names}}' | grep -q "^${container}$" 2>/dev/null; then
        register_count=$(docker logs $container 2>&1 | grep "用户注册成功.*testuser$TIMESTAMP" | wc -l 2>/dev/null || echo "0")
        login_count=$(docker logs $container 2>&1 | grep "用户登录成功.*testuser$TIMESTAMP" | wc -l 2>/dev/null || echo "0")
        total_count=$((register_count + login_count))
        port=$(docker port $container 8081 2>/dev/null | cut -d':' -f2)

        if [ ! -z "$port" ]; then
            USER_SERVICE_COUNT[$port]=$total_count
            log_info "$container (端口 $port): $total_count 次请求 (注册:$register_count, 登录:$login_count)"
        fi
    fi
done

echo ""
log "=========================================="
log "负载均衡统计汇总"
log "=========================================="
echo ""

# Film-Service 汇总
log "${BLUE}Film-Service 请求分布:${NC}"
film_total=0
for port in "${!FILM_SERVICE_COUNT[@]}"
do
    count=${FILM_SERVICE_COUNT[$port]}
    film_total=$((film_total + count))
    percentage=$(awk "BEGIN {printf \"%.1f\", ($count/10)*100}")
    log "  端口 $port: $count 次 (${percentage}%)"
done
log "  总计: $film_total 次"
echo ""

# User-Service 汇总
log "${BLUE}User-Service 请求分布:${NC}"
user_total=0
for port in "${!USER_SERVICE_COUNT[@]}"
do
    count=${USER_SERVICE_COUNT[$port]}
    user_total=$((user_total + count))
    percentage=$(awk "BEGIN {printf \"%.1f\", ($count/2)*100}")
    log "  端口 $port: $count 次 (${percentage}%)"
done
log "  总计: $user_total 次"
echo ""

log "=========================================="
log "测试日志已保存到: $LOG_FILE"
log "=========================================="
echo ""

# 检查负载均衡是否均匀
log "${YELLOW}负载均衡评估:${NC}"
echo ""

# 评估Film-Service
if [ $film_total -gt 0 ]; then
    expected_per_instance=$(awk "BEGIN {printf \"%.1f\", 10/3}")
    log_info "Film-Service: 预期每实例处理 ~${expected_per_instance} 次请求"

    balanced=true
    for port in "${!FILM_SERVICE_COUNT[@]}"
    do
        count=${FILM_SERVICE_COUNT[$port]}
        if [ $count -lt 2 ] || [ $count -gt 5 ]; then
            balanced=false
        fi
    done

    if [ "$balanced" = true ]; then
        log_success "Film-Service 负载均衡状态: ✓ 均匀"
    else
        log_error "Film-Service 负载均衡状态: ✗ 不均匀"
    fi
fi

echo ""

# 评估User-Service
if [ $user_total -gt 0 ]; then
    # 计算运行的实例数
    running_user_services=${#USER_SERVICE_COUNT[@]}
    expected_per_instance=$(awk "BEGIN {printf \"%.2f\", 2.0/$running_user_services}")
    log_info "User-Service: 预期每实例处理 ~${expected_per_instance} 次请求"

    balanced=true
    for port in "${!USER_SERVICE_COUNT[@]}"
    do
        count=${USER_SERVICE_COUNT[$port]}
        if [ $count -gt 2 ]; then
            balanced=false
        fi
    done

    if [ "$balanced" = true ]; then
        log_success "User-Service 负载均衡状态: ✓ 均匀"
    else
        log_error "User-Service 负载均衡状态: ✗ 不均匀（请求较少，正常）"
    fi
fi

echo ""
log "测试完成!"
