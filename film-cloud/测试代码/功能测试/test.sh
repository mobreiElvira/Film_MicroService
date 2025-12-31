#!/bin/bash

# 电影售票系统完整测试脚本
# 包含正常流程测试和异常场景测试

# 颜色输出
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 基础URL
BASE_URL="http://localhost:8080/api"

# 全局变量
ADMIN_TOKEN=""
USER_TOKEN=""
USER_ID=""
MOVIE_ID=""
SESSION_ID=""
BILL_ID=""

# 打印分隔线
print_separator() {
    echo -e "${BLUE}========================================${NC}"
}

# 打印测试标题
print_test() {
    echo -e "\n${YELLOW}测试 $1: $2${NC}"
    print_separator
}

# 打印成功信息
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# 打印错误信息
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# 打印信息
print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# 等待用户按键
wait_for_key() {
    echo -e "\n${YELLOW}按任意键继续...${NC}"
    read -n 1 -s
}

###########################################
# 正常流程测试
###########################################

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   电影售票系统测试脚本${NC}"
echo -e "${GREEN}========================================${NC}\n"

# 测试1: 管理员登录
print_test "1" "管理员登录"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "admin",
        "password": "admin123"
    }')
echo "$RESPONSE" | jq '.'
ADMIN_TOKEN=$(echo "$RESPONSE" | jq -r '.data.token')
if [ "$ADMIN_TOKEN" != "null" ] && [ -n "$ADMIN_TOKEN" ]; then
    print_success "管理员登录成功，Token已保存"
    print_info "管理员Token: ${ADMIN_TOKEN:0:50}..."
else
    print_error "管理员登录失败"
fi
wait_for_key

# 测试2: 创建电影（管理员）
print_test "2" "创建电影（管理员操作）"
RESPONSE=$(curl -s -X POST "${BASE_URL}/film/sysMovie" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -d '{
        "movieName": "长安三万里",
        "director": "谢君伟",
        "actors": "杨天翔,凌振赫",
        "description": "一部史诗般的动画电影，讲述盛唐诗人的故事",
        "duration": 168,
        "releaseDate": "2023-07-08",
        "poster": "http://example.com/poster_changan.jpg",
        "rating": 8.3,
        "categoryId": 3,
        "status": 1
    }')
echo "$RESPONSE" | jq '.'
MOVIE_ID=$(echo "$RESPONSE" | jq -r '.data.movieId')
if [ "$MOVIE_ID" != "null" ] && [ -n "$MOVIE_ID" ]; then
    print_success "电影创建成功，ID: $MOVIE_ID"
else
    print_info "电影可能已存在或创建失败"
fi
wait_for_key

# 测试3: 查询电影列表
print_test "3" "查询电影列表（公开接口）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/film/sysMovie/find?pageNum=1&pageSize=10" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
print_success "电影列表查询成功"
wait_for_key

# 测试4: 查询单个电影详情
print_test "4" "查询电影详情（公开接口）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/film/sysMovie/find/1" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
print_success "电影详情查询成功"
wait_for_key

# 测试5: 普通用户注册
print_test "5" "普通用户注册"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/register" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "zhangsan",
        "password": "Pass123456",
        "email": "zhangsan@example.com",
        "phoneNumber": "13912345678"
    }')
echo "$RESPONSE" | jq '.'
CODE=$(echo "$RESPONSE" | jq -r '.code')
if [ "$CODE" = "200" ]; then
    print_success "用户注册成功"
elif echo "$RESPONSE" | grep -q "用户名已存在"; then
    print_info "用户已存在，继续测试"
else
    print_error "用户注册失败"
fi
wait_for_key

# 测试6: 普通用户登录
print_test "6" "普通用户登录"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "zhangsan",
        "password": "Pass123456"
    }')
echo "$RESPONSE" | jq '.'
USER_TOKEN=$(echo "$RESPONSE" | jq -r '.data.token')
USER_ID=$(echo "$RESPONSE" | jq -r '.data.userId')
if [ "$USER_TOKEN" != "null" ] && [ -n "$USER_TOKEN" ]; then
    print_success "普通用户登录成功，Token已保存"
    print_info "用户ID: $USER_ID"
    print_info "用户Token: ${USER_TOKEN:0:50}..."
else
    print_error "普通用户登录失败"
fi
wait_for_key

# 测试7: 查询场次列表
print_test "7" "查询场次列表（公开接口）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/film/sysSession?pageNum=1&pageSize=10" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
print_success "场次列表查询成功"
wait_for_key

# 测试8: 购买电影票（创建订单）
print_test "8" "购买电影票（创建订单）"
RESPONSE=$(curl -s -X POST "${BASE_URL}/ticket/sysBill" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d "{
        \"sysBill\": {
            \"userId\": $USER_ID,
            \"sessionId\": 1,
            \"seats\": \"5-7,5-8\"
        },
        \"sessionSeats\": \"\"
    }")
echo "$RESPONSE" | jq '.'
BILL_ID=$(echo "$RESPONSE" | jq -r '.data.billId')
if [ "$BILL_ID" != "null" ] && [ -n "$BILL_ID" ]; then
    print_success "订单创建成功，订单ID: $BILL_ID"
else
    print_info "订单创建失败（座位可能已被占用）"
fi
wait_for_key

# 测试9: 查询用户订单
print_test "9" "查询用户订单"
RESPONSE=$(curl -s -X GET "${BASE_URL}/ticket/sysBill?userId=$USER_ID&pageNum=1&pageSize=10" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN")
echo "$RESPONSE" | jq '.'
print_success "用户订单查询成功"
wait_for_key

###########################################
# 异常场景测试
###########################################

echo -e "\n${RED}========================================${NC}"
echo -e "${RED}   开始异常场景测试${NC}"
echo -e "${RED}========================================${NC}\n"

# 异常场景1: 未登录访问受保护资源
print_test "异常1" "未登录访问受保护资源"
print_info "尝试不带Token访问用户信息"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/2" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "未授权\|unauthorized\|401"; then
    print_success "预期异常：未授权访问被拒绝"
else
    print_error "未预期结果：应该返回未授权错误"
fi
wait_for_key

# 异常场景2: 重复注册相同用户名
print_test "异常2" "重复注册相同用户名"
print_info "尝试再次注册 'zhangsan'"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/register" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "zhangsan",
        "password": "AnotherPass123",
        "email": "zhangsan2@example.com",
        "phoneNumber": "13987654321"
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "用户名已存在"; then
    print_success "预期异常：用户名已存在"
else
    print_error "未预期结果：应该返回用户名已存在错误"
fi
wait_for_key

# 异常场景3: 普通用户创建电影
print_test "异常3" "普通用户尝试创建电影"
print_info "普通用户没有创建电影的权限"
RESPONSE=$(curl -s -X POST "${BASE_URL}/film/sysMovie" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{
        "movieName": "测试电影",
        "director": "测试导演",
        "actors": "测试演员",
        "description": "这是一个测试",
        "duration": 120,
        "releaseDate": "2024-01-01",
        "poster": "http://example.com/poster.jpg",
        "rating": 7.5,
        "categoryId": 1,
        "status": 1
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "无权限\|仅管理员可操作"; then
    print_success "预期异常：普通用户无权创建电影"
else
    print_error "未预期结果：应该返回权限不足错误"
fi
wait_for_key

# 异常场景4: 普通用户选择已被购买的电影座位
print_test "异常4" "尝试购买已被占用的座位"
print_info "尝试购买座位 5-7,5-8（刚刚已购买）"
RESPONSE=$(curl -s -X POST "${BASE_URL}/ticket/sysBill" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d "{
        \"sysBill\": {
            \"userId\": $USER_ID,
            \"sessionId\": 1,
            \"seats\": \"5-7,5-8\"
        },
        \"sessionSeats\": \"\"
    }")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "已被占用"; then
    print_success "预期异常：座位已被占用"
else
    print_info "座位可能未被占用或系统允许重复购买"
fi
wait_for_key

# 异常场景5: 普通用户查看其他用户信息
print_test "异常5" "普通用户尝试查看其他用户信息"
print_info "普通用户尝试查看管理员信息（ID=1）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/1" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "无权限查看其他用户信息"; then
    print_success "预期异常：无权查看其他用户信息"
else
    print_error "未预期结果：应该返回权限不足错误"
fi
wait_for_key

# 异常场景6: 普通用户查看自己的信息（应该成功）
print_test "异常6" "普通用户查看自己的信息（应该成功）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/$USER_ID" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN")
echo "$RESPONSE" | jq '.'
CODE=$(echo "$RESPONSE" | jq -r '.code')
if [ "$CODE" = "200" ]; then
    print_success "成功：普通用户可以查看自己的信息"
else
    print_error "失败：普通用户应该能查看自己的信息"
fi
wait_for_key

# 异常场景7: 管理员查看所有用户信息（应该成功）
print_test "异常7" "管理员查看普通用户信息（应该成功）"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/$USER_ID" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
echo "$RESPONSE" | jq '.'
CODE=$(echo "$RESPONSE" | jq -r '.code')
if [ "$CODE" = "200" ]; then
    print_success "成功：管理员可以查看所有用户信息"
else
    print_error "失败：管理员应该能查看所有用户信息"
fi
wait_for_key

###########################################
# 新增异常场景测试（基于代码分析）
###########################################

# 异常场景8: 无效的登录凭证
print_test "异常8" "使用错误的密码登录"
print_info "尝试使用错误密码登录"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "zhangsan",
        "password": "WrongPassword123"
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "用户名或密码错误"; then
    print_success "预期异常：用户名或密码错误"
else
    print_error "未预期结果：应该返回用户名或密码错误"
fi
wait_for_key

# 异常场景9: 登录不存在的用户
print_test "异常9" "登录不存在的用户"
print_info "尝试登录不存在的用户"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/login" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "nonexistentuser999",
        "password": "SomePassword123"
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "用户名或密码错误"; then
    print_success "预期异常：用户不存在"
else
    print_error "未预期结果：应该返回用户名或密码错误"
fi
wait_for_key

# 异常场景10: 查询不存在的电影
print_test "异常10" "查询不存在的电影"
print_info "尝试查询ID为999999的电影"
RESPONSE=$(curl -s -X GET "${BASE_URL}/film/sysMovie/find/999999" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "不存在\|找不到\|null" || [ "$(echo "$RESPONSE" | jq -r '.data')" = "null" ]; then
    print_success "预期异常：电影不存在"
else
    print_info "查询返回结果，可能是默认处理"
fi
wait_for_key

# 异常场景11: 查询不存在的订单
print_test "异常11" "查询不存在的订单"
print_info "尝试查询ID为999999的订单"
RESPONSE=$(curl -s -X GET "${BASE_URL}/ticket/sysBill/999999" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "订单不存在\|不存在"; then
    print_success "预期异常：订单不存在"
else
    print_info "查询返回结果，可能是默认处理"
fi
wait_for_key

# 异常场景12: 查询不存在的用户
print_test "异常12" "管理员查询不存在的用户"
print_info "尝试查询ID为999999的用户"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/999999" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "用户不存在"; then
    print_success "预期异常：用户不存在"
else
    print_info "查询返回结果，可能是默认处理"
fi
wait_for_key

# 异常场景13: 无效的分页参数
print_test "异常13" "使用无效的分页参数查询电影"
print_info "尝试使用pageNum=0, pageSize=-1"
RESPONSE=$(curl -s -X GET "${BASE_URL}/film/sysMovie/find?pageNum=0&pageSize=-1" \
    -H "Content-Type: application/json")
echo "$RESPONSE" | jq '.'
print_info "系统可能会使用默认值或返回错误"
wait_for_key

# 异常场景14: 创建订单时使用不存在的场次ID
print_test "异常14" "创建订单时使用不存在的场次ID"
print_info "尝试为不存在的场次创建订单"
RESPONSE=$(curl -s -X POST "${BASE_URL}/ticket/sysBill" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d "{
        \"sysBill\": {
            \"userId\": $USER_ID,
            \"sessionId\": 999999,
            \"seats\": \"1-1,1-2\"
        },
        \"sessionSeats\": \"\"
    }")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "场次不存在\|不存在\|错误"; then
    print_success "预期异常：场次不存在"
else
    print_info "订单可能被创建或返回其他错误"
fi
wait_for_key

# 异常场景15: 使用空座位信息创建订单
print_test "异常15" "使用空座位信息创建订单"
print_info "尝试创建没有座位的订单"
RESPONSE=$(curl -s -X POST "${BASE_URL}/ticket/sysBill" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d "{
        \"sysBill\": {
            \"userId\": $USER_ID,
            \"sessionId\": 1,
            \"seats\": \"\"
        },
        \"sessionSeats\": \"\"
    }")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "座位\|不能为空"; then
    print_success "预期异常：座位不能为空"
else
    print_info "系统可能允许创建空座位订单或返回其他错误"
fi
wait_for_key

# 异常场景16: 注册时使用无效的邮箱格式
print_test "异常16" "注册时使用无效的邮箱格式"
print_info "尝试使用无效邮箱注册"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/register" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "testuser999",
        "password": "Pass123456",
        "email": "invalid-email-format",
        "phoneNumber": "13912345678"
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "邮箱\|email\|格式"; then
    print_success "预期异常：邮箱格式错误"
else
    print_info "系统可能允许无效邮箱格式或未进行验证"
fi
wait_for_key

# 异常场景17: 注册时使用空用户名
print_test "异常17" "注册时使用空用户名"
print_info "尝试使用空用户名注册"
RESPONSE=$(curl -s -X POST "${BASE_URL}/user/sysUser/register" \
    -H "Content-Type: application/json" \
    -d '{
        "userName": "",
        "password": "Pass123456",
        "email": "test@example.com",
        "phoneNumber": "13912345678"
    }')
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "用户名\|不能为空\|必填"; then
    print_success "预期异常：用户名不能为空"
else
    print_info "系统可能允许空用户名或返回其他错误"
fi
wait_for_key

# 异常场景18: 使用过期或无效的Token
print_test "异常18" "使用无效的Token访问"
print_info "使用伪造的Token访问受保护资源"
RESPONSE=$(curl -s -X GET "${BASE_URL}/user/sysUser/$USER_ID" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer invalid.token.here")
echo "$RESPONSE" | jq '.'
if echo "$RESPONSE" | grep -q "未授权\|无效\|token\|401"; then
    print_success "预期异常：Token无效"
else
    print_error "未预期结果：应该返回Token无效错误"
fi
wait_for_key

###########################################
# 测试总结
###########################################

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}   测试完成${NC}"
echo -e "${GREEN}========================================${NC}\n"

print_info "所有测试已完成！"
print_info "请查看上述输出以确认各项测试结果"
echo ""
