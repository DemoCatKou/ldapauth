#!/bin/bash
# ============================================================================
# LdapAuth 快速启动脚本
# ============================================================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 项目根目录
PROJECT_ROOT="/Users/kent/ws/ldapauth"
cd "$PROJECT_ROOT"

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}   LdapAuth 启动脚本${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# 检查环境变量文件
if [ ! -f "env.conf" ]; then
    echo -e "${RED}❌ 错误：env.conf 文件不存在！${NC}"
    echo -e "${YELLOW}请先复制并修改配置文件：${NC}"
    echo -e "  cp env.conf.example env.conf"
    echo -e "  vim env.conf"
    exit 1
fi

# 加载环境变量
echo -e "${GREEN}📝 正在加载环境变量...${NC}"
source env.conf

# 检查必需的环境变量
echo -e "${GREEN}🔍 检查环境变量...${NC}"
REQUIRED_VARS=(
    "JWT_SECRET"
    "JWT_REFRESH_SECRET"
    "DATABASE_HOST"
    "DATABASE_PORT"
    "DATABASE_NAME"
    "DATABASE_USER"
    "DATABASE_PWD"
    "REDIS_HOST"
    "REDIS_PORT"
    "MINIO_ENDPOINT"
    "MINIO_ACCESSKEY"
    "MINIO_SECRETKEY"
    "MINIO_BUCKETNAME"
)

MISSING_VARS=0
for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        echo -e "${RED}  ❌ 缺少环境变量: $var${NC}"
        MISSING_VARS=$((MISSING_VARS + 1))
    else
        echo -e "${GREEN}  ✓ $var${NC}"
    fi
done

if [ $MISSING_VARS -gt 0 ]; then
    echo -e "${RED}❌ 错误：缺少 $MISSING_VARS 个必需的环境变量${NC}"
    echo -e "${YELLOW}请检查 env.conf 文件${NC}"
    exit 1
fi

# 检查数据库连接
echo -e "${GREEN}🔍 检查数据库连接...${NC}"
if command -v mysql &> /dev/null; then
    if mysql -h"$DATABASE_HOST" -P"$DATABASE_PORT" -u"$DATABASE_USER" -p"$DATABASE_PWD" -e "USE $DATABASE_NAME;" 2>/dev/null; then
        echo -e "${GREEN}  ✓ 数据库连接成功${NC}"
    else
        echo -e "${YELLOW}  ⚠️  警告：无法连接到数据库${NC}"
        echo -e "${YELLOW}     请确保 MySQL 已启动且配置正确${NC}"
    fi
else
    echo -e "${YELLOW}  ⚠️  未安装 mysql 客户端，跳过数据库检查${NC}"
fi

# 检查 JAR 文件
JAR_FILE="ldapauth-web/target/ldapauth-mgt-boot-1.0.2.jar"
if [ ! -f "$JAR_FILE" ]; then
    echo -e "${RED}❌ 错误：找不到 JAR 文件: $JAR_FILE${NC}"
    echo -e "${YELLOW}请先编译项目：${NC}"
    echo -e "  mvn clean package -DskipTests"
    exit 1
fi

echo -e "${GREEN}✓ JAR 文件: $JAR_FILE${NC}"

# 检查端口占用
PORT=6501
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  警告：端口 $PORT 已被占用${NC}"
    echo -e "${YELLOW}   正在尝试停止旧进程...${NC}"
    PID=$(lsof -Pi :$PORT -sTCP:LISTEN -t)
    kill -9 $PID 2>/dev/null || true
    sleep 2
    echo -e "${GREEN}✓ 旧进程已停止${NC}"
fi

# 创建日志目录
mkdir -p logs

# 启动应用
echo ""
echo -e "${GREEN}🚀 正在启动 LdapAuth...${NC}"
echo -e "${YELLOW}   日志文件: logs/ldapauth.log${NC}"
echo ""

nohup java -jar "$JAR_FILE" \
    --spring.profiles.active=dev \
    > logs/ldapauth.log 2>&1 &

APP_PID=$!
echo $APP_PID > ldapauth.pid

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ LdapAuth 已启动${NC}"
echo -e "${GREEN}================================${NC}"
echo -e "  PID: $APP_PID"
echo -e "  端口: $PORT"
echo -e "  前端: http://localhost:6500"
echo -e "  后端: http://localhost:6501"
echo -e ""
echo -e "${YELLOW}查看日志：${NC}"
echo -e "  tail -f logs/ldapauth.log"
echo -e ""
echo -e "${YELLOW}停止应用：${NC}"
echo -e "  ./stop.sh"
echo -e "  或者: kill $APP_PID"
echo -e "${GREEN}================================${NC}"

# 等待启动
echo -e "${GREEN}⏳ 等待应用启动（30秒）...${NC}"
sleep 30

# 检查健康状态
if curl -s http://localhost:6501/actuator/health > /dev/null 2>&1; then
    echo -e "${GREEN}✅ 应用启动成功！${NC}"
    echo -e "${GREEN}   访问: http://localhost:6501${NC}"
else
    echo -e "${YELLOW}⚠️  应用可能还在启动中，请稍后查看日志${NC}"
    echo -e "${YELLOW}   tail -f logs/ldapauth.log${NC}"
fi
