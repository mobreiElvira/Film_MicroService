#!/bin/bash

################################################################################
# 电影院微服务系统 - Docker Compose 部署脚本
# 环境要求: Ubuntu + Docker + Docker Compose + Maven 3.9 + OpenJDK 17
# 说明: 使用已打包的JAR文件，通过Docker Compose构建并启动所有服务
################################################################################

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 项目路径
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$PROJECT_DIR/logs"

# 微服务列表
SERVICES=("user-service" "film-service" "ticket-service" "gateway-service")

################################################################################
# 工具函数
################################################################################

print_banner() {
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║     电影院微服务系统 - Docker Compose 部署脚本 v2.0          ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓ SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[⚠ WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗ ERROR]${NC} $1"
}

print_step() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

################################################################################
# 环境检查
################################################################################

check_environment() {
    print_step "步骤 1: 检查系统环境"

    # 检查操作系统
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        print_info "操作系统: $NAME $VERSION"
    else
        print_warning "无法检测操作系统版本"
    fi

    # 检查Docker
    print_info "检查 Docker..."
    if ! command -v docker &> /dev/null; then
        print_error "Docker 未安装！"
        print_info "请运行: sudo apt-get update && sudo apt-get install -y docker.io"
        exit 1
    fi

    if ! sudo docker ps &> /dev/null; then
        print_error "Docker 服务未运行！"
        print_info "请运行: sudo systemctl start docker && sudo systemctl enable docker"
        exit 1
    fi

    docker_version=$(docker --version)
    print_success "Docker 已安装: $docker_version"

    # 检查Docker Compose
    print_info "检查 Docker Compose..."
    if command -v docker-compose &> /dev/null; then
        compose_cmd="docker-compose"
        compose_version=$(docker-compose --version)
        print_success "Docker Compose 已安装: $compose_version"
    elif docker compose version &> /dev/null; then
        compose_cmd="docker compose"
        compose_version=$(docker compose version)
        print_success "Docker Compose (plugin) 已安装: $compose_version"
    else
        print_error "Docker Compose 未安装！"
        print_info "请运行: sudo apt-get install -y docker-compose"
        exit 1
    fi

    # 检查Java (用于本地打包)
    print_info "检查 Java 环境..."
    if command -v java &> /dev/null; then
        java_version=$(java -version 2>&1 | head -n 1)
        print_success "Java 已安装: $java_version"
    else
        print_warning "Java 未安装 (如果JAR文件已存在，可忽略)"
    fi

    # 检查Maven (用于本地打包)
    print_info "检查 Maven 环境..."
    if command -v mvn &> /dev/null; then
        mvn_version=$(mvn -version | head -n 1)
        print_success "Maven 已安装: $mvn_version"
    else
        print_warning "Maven 未安装 (如果JAR文件已存在，可忽略)"
    fi

    # 保存compose命令
    export COMPOSE_CMD="$compose_cmd"
}

################################################################################
# 检查并打包JAR文件
################################################################################

check_and_build_jars() {
    print_step "步骤 2: 检查并打包 JAR 文件"

    local need_build=false

    # 检查每个服务的JAR文件
    for service in "${SERVICES[@]}"; do
        jar_file="$PROJECT_DIR/$service/target/$service.jar"

        if [ -f "$jar_file" ]; then
            jar_size=$(du -h "$jar_file" | cut -f1)
            print_success "$service.jar 已存在 ($jar_size)"
        else
            print_warning "$service.jar 不存在，需要打包"
            need_build=true
        fi
    done

    # 如果需要打包
    if [ "$need_build" = true ]; then
        if ! command -v mvn &> /dev/null; then
            print_error "Maven 未安装，无法打包！"
            print_info "请先安装 Maven: sudo apt-get install -y maven"
            exit 1
        fi

        print_info "开始 Maven 打包..."

        for service in "${SERVICES[@]}"; do
            print_info "打包 $service..."
            cd "$PROJECT_DIR/$service"

            if mvn clean package -DskipTests -q; then
                jar_file="target/$service.jar"
                if [ -f "$jar_file" ]; then
                    jar_size=$(du -h "$jar_file" | cut -f1)
                    print_success "$service 打包成功 ($jar_size)"
                else
                    print_error "$service 打包失败：JAR文件未生成"
                    exit 1
                fi
            else
                print_error "$service Maven 打包失败"
                exit 1
            fi
        done

        cd "$PROJECT_DIR"
    else
        print_success "所有 JAR 文件已就绪"
    fi
}

################################################################################
# 验证Docker相关文件
################################################################################

verify_docker_files() {
    print_step "步骤 3: 验证 Docker 相关文件"

    # 检查docker-compose.yml
    if [ -f "$PROJECT_DIR/docker-compose.yml" ]; then
        print_success "docker-compose.yml 文件存在"
    else
        print_error "docker-compose.yml 文件不存在！"
        exit 1
    fi

    # 检查每个服务的Dockerfile
    for service in "${SERVICES[@]}"; do
        dockerfile="$PROJECT_DIR/$service/Dockerfile"
        if [ -f "$dockerfile" ]; then
            print_success "$service/Dockerfile 存在"
        else
            print_error "$service/Dockerfile 不存在！"
            exit 1
        fi
    done

    # 检查pom.xml
    for service in "${SERVICES[@]}"; do
        pom_file="$PROJECT_DIR/$service/pom.xml"
        if [ -f "$pom_file" ]; then
            print_success "$service/pom.xml 存在"
        else
            print_warning "$service/pom.xml 不存在"
        fi
    done
}

################################################################################
# 清理旧容器
################################################################################

clean_old_containers() {
    print_step "步骤 4: 清理旧容器和镜像"

    cd "$PROJECT_DIR"

    print_info "停止并删除旧容器..."
    if sudo $COMPOSE_CMD down -v 2>/dev/null; then
        print_success "旧容器已清理"
    else
        print_info "没有需要清理的容器"
    fi

    # 询问是否清理镜像
    read -p "是否清理旧的Docker镜像？(y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "清理项目相关的Docker镜像..."
        for service in "${SERVICES[@]}"; do
            image_name="film-${service}"
            if sudo docker images | grep -q "$image_name"; then
                sudo docker rmi -f $(sudo docker images | grep "$image_name" | awk '{print $3}') 2>/dev/null || true
            fi
        done
        print_success "镜像清理完成"
    fi
}

################################################################################
# Docker Compose 构建并启动
################################################################################

docker_compose_up() {
    print_step "步骤 5: Docker Compose 构建并启动服务"

    cd "$PROJECT_DIR"

    print_info "执行: sudo $COMPOSE_CMD up -d --build"
    print_warning "这可能需要几分钟时间，请耐心等待..."
    echo ""

    # 执行docker-compose up
    if sudo $COMPOSE_CMD up -d --build; then
        print_success "Docker Compose 启动成功！"
    else
        print_error "Docker Compose 启动失败！"
        print_info "请查看错误日志: sudo $COMPOSE_CMD logs"
        exit 1
    fi
}

################################################################################
# 健康检查
################################################################################

health_check() {
    print_step "步骤 6: 服务健康检查"

    print_info "等待服务启动 (30秒)..."
    sleep 30

    # 检查容器状态
    print_info "检查容器运行状态..."
    sudo $COMPOSE_CMD ps

    echo ""
    print_info "检查各服务健康状态..."

    # 定义健康检查端点
    declare -A health_endpoints=(
        ["Nacos"]="http://localhost:8848/nacos/"
        ["Gateway"]="http://localhost:8080/actuator/health"
        ["User-Service"]="http://localhost:8081/actuator/health"
        ["Film-Service"]="http://localhost:8082/actuator/health"
        ["Ticket-Service"]="http://localhost:8083/actuator/health"
    )

    local all_healthy=true
    for service in "${!health_endpoints[@]}"; do
        url="${health_endpoints[$service]}"

        if curl -s -f "$url" > /dev/null 2>&1; then
            print_success "$service 健康检查通过"
        else
            print_warning "$service 尚未就绪"
            all_healthy=false
        fi
    done

    if [ "$all_healthy" = true ]; then
        print_success "所有服务健康检查通过！"
    else
        print_warning "部分服务尚未就绪，请稍后再次检查"
        print_info "查看日志: sudo $COMPOSE_CMD logs -f [service-name]"
    fi
}

################################################################################
# 检查Nacos服务注册
################################################################################

check_nacos_registry() {
    print_step "步骤 7: 检查 Nacos 服务注册"

    sleep 10  # 额外等待时间

    print_info "查询 Nacos 注册的服务..."

    for service in "${SERVICES[@]}"; do
        response=$(curl -s "http://localhost:8848/nacos/v1/ns/instance/list?serviceName=${service}" 2>/dev/null || echo "{}")

        if echo "$response" | grep -q "\"hosts\""; then
            instance_count=$(echo "$response" | grep -o '"hosts":\[' | wc -l)
            if [ "$instance_count" -gt 0 ]; then
                print_success "$service 已注册到 Nacos"
            else
                print_warning "$service 未注册到 Nacos"
            fi
        else
            print_warning "$service Nacos 注册状态未知"
        fi
    done
}

################################################################################
# 打印部署信息
################################################################################

print_deployment_info() {
    print_step "部署完成！"

    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║               🎉 系统部署成功！访问信息如下                    ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}【核心服务】${NC}"
    echo -e "  🌐 API网关:          http://localhost:8080"
    echo -e "  👤 用户服务:         http://localhost:8081"
    echo -e "  🎬 电影服务:         http://localhost:8082"
    echo -e "  🎫 票务服务:         http://localhost:8083"
    echo ""
    echo -e "${YELLOW}【基础设施】${NC}"
    echo -e "  📡 Nacos控制台:      http://localhost:8848/nacos"
    echo -e "     用户名/密码:     nacos / nacos"
    echo ""
    echo -e "  📊 Prometheus:       http://localhost:9090"
    echo -e "  📈 Grafana:          http://localhost:3000"
    echo -e "     用户名/密码:     admin / admin123"
    echo ""
    echo -e "${YELLOW}【数据库】${NC}"
    echo -e "  🗄️  MySQL-User:       localhost:3307"
    echo -e "  🗄️  MySQL-Film:       localhost:3308"
    echo -e "  🗄️  MySQL-Ticket:     localhost:3309"
    echo -e "     用户名/密码:     root / film_root_2025"
    echo ""
    echo -e "${YELLOW}【常用命令】${NC}"
    echo -e "  # 查看所有容器状态"
    echo -e "  sudo $COMPOSE_CMD ps"
    echo ""
    echo -e "  # 查看服务日志"
    echo -e "  sudo $COMPOSE_CMD logs -f [service-name]"
    echo ""
    echo -e "  # 停止所有服务"
    echo -e "  bash run.sh stop"
    echo ""
    echo -e "  # 重启所有服务"
    echo -e "  bash run.sh restart"
    echo ""
    echo -e "  # 运行测试脚本"
    echo -e "  bash test.sh                    # 接口功能测试"
    echo -e "  bash test_circuit_breaker.sh    # 熔断器测试"
    echo -e "  bash test_load_balancer.sh      # 负载均衡测试"
    echo -e "  bash test_auth.sh               # 认证授权测试"
    echo -e "  bash test_monitoring.sh         # 服务监控测试"
    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

################################################################################
# 停止服务
################################################################################

stop_services() {
    print_step "停止所有服务"

    cd "$PROJECT_DIR"

    if sudo $COMPOSE_CMD down; then
        print_success "所有服务已停止"
    else
        print_error "停止服务失败"
        exit 1
    fi
}

################################################################################
# 重启服务
################################################################################

restart_services() {
    print_step "重启所有服务"

    stop_services
    sleep 3
    docker_compose_up
    health_check
    check_nacos_registry
    print_deployment_info
}

################################################################################
# 查看服务状态
################################################################################

show_status() {
    print_step "服务运行状态"

    cd "$PROJECT_DIR"

    echo -e "${CYAN}容器状态:${NC}"
    sudo $COMPOSE_CMD ps

    echo ""
    echo -e "${CYAN}服务健康检查:${NC}"

    declare -A endpoints=(
        ["Gateway"]="http://localhost:8080/actuator/health"
        ["User"]="http://localhost:8081/actuator/health"
        ["Film"]="http://localhost:8082/actuator/health"
        ["Ticket"]="http://localhost:8083/actuator/health"
        ["Nacos"]="http://localhost:8848/nacos/"
    )

    for service in "${!endpoints[@]}"; do
        url="${endpoints[$service]}"
        if curl -s -f "$url" > /dev/null 2>&1; then
            echo -e "  ${GREEN}✓${NC} $service: 运行正常"
        else
            echo -e "  ${RED}✗${NC} $service: 不可访问"
        fi
    done
}

################################################################################
# 查看日志
################################################################################

view_logs() {
    local service=$1

    cd "$PROJECT_DIR"

    if [ -z "$service" ]; then
        print_info "显示所有服务日志..."
        sudo $COMPOSE_CMD logs -f
    else
        print_info "显示 $service 日志..."
        sudo $COMPOSE_CMD logs -f "$service"
    fi
}

################################################################################
# 显示帮助信息
################################################################################

show_help() {
    echo -e "${CYAN}电影院微服务系统 - Docker Compose 部署脚本${NC}"
    echo ""
    echo "用法: $0 [命令] [选项]"
    echo ""
    echo "命令:"
    echo "  start           - 完整部署（清理+构建+启动）"
    echo "  up              - 快速启动已有容器（不清理、不重建）★推荐"
    echo "  stop            - 停止所有服务"
    echo "  restart         - 重启所有服务"
    echo "  status          - 查看服务状态"
    echo "  logs [service]  - 查看日志（可选指定服务名）"
    echo "  build           - 仅打包JAR文件，不启动服务"
    echo "  clean           - 清理容器和镜像"
    echo "  help            - 显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 up                 # 启动已有容器（最快）"
    echo "  $0 start              # 完整部署（首次使用）"
    echo "  $0 stop               # 停止所有服务"
    echo "  $0 logs gateway       # 查看网关日志"
    echo "  $0 status             # 查看服务状态"
    echo ""
}

################################################################################
# 主函数
################################################################################

main() {
    local command=${1:-start}

    case "$command" in
        start)
            print_banner
            check_environment
            check_and_build_jars
            verify_docker_files
            clean_old_containers
            docker_compose_up
            health_check
            check_nacos_registry
            print_deployment_info
            ;;
        stop)
            check_environment
            stop_services
            ;;
        restart)
            check_environment
            restart_services
            ;;
        status)
            check_environment
            show_status
            ;;
        logs)
            check_environment
            view_logs "$2"
            ;;
        build)
            print_banner
            check_environment
            check_and_build_jars
            ;;
        clean)
            check_environment
            clean_old_containers
            ;;
        up)
            # 快速启动已有容器（不清理、不重建）
            print_step "启动已有容器"
            check_environment
            cd "$PROJECT_DIR"
            print_info "执行: sudo $COMPOSE_CMD start"
            if sudo $COMPOSE_CMD start; then
                print_success "容器启动成功！"
                sleep 5
                show_status
            else
                print_error "容器启动失败！"
                exit 1
            fi
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "未知命令: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 捕获中断信号
trap 'print_warning "\n检测到中断信号，正在退出..."; exit 130' INT TERM

# 执行主函数
main "$@"
