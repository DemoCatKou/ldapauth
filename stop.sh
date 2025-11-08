#!/bin/bash
# ============================================================================
# LdapAuth 停止脚本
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

echo -e "${YELLOW}正在停止 LdapAuth...${NC}"

# 方法1: 从 PID 文件停止
if [ -f "ldapauth.pid" ]; then
    PID=$(cat ldapauth.pid)
    if ps -p $PID > /dev/null 2>&1; then
        echo -e "${GREEN}发现进程: $PID${NC}"
        kill -15 $PID
        
        # 等待进程退出
        for i in {1..10}; do
            if ! ps -p $PID > /dev/null 2>&1; then
                echo -e "${GREEN}✅ LdapAuth 已停止${NC}"
                rm -f ldapauth.pid
                exit 0
            fi
            sleep 1
        done
        
        # 强制停止
        echo -e "${YELLOW}进程未响应，强制停止...${NC}"
        kill -9 $PID
        rm -f ldapauth.pid
        echo -e "${GREEN}✅ LdapAuth 已强制停止${NC}"
        exit 0
    else
        echo -e "${YELLOW}PID 文件中的进程已不存在${NC}"
        rm -f ldapauth.pid
    fi
fi

# 方法2: 通过端口查找进程
PORT=6501
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; then
    PID=$(lsof -Pi :$PORT -sTCP:LISTEN -t)
    echo -e "${GREEN}发现占用端口 $PORT 的进程: $PID${NC}"
    kill -15 $PID
    sleep 2
    
    if ! ps -p $PID > /dev/null 2>&1; then
        echo -e "${GREEN}✅ LdapAuth 已停止${NC}"
    else
        kill -9 $PID
        echo -e "${GREEN}✅ LdapAuth 已强制停止${NC}"
    fi
    exit 0
fi

# 方法3: 通过进程名查找
if pgrep -f "ldapauth-mgt-boot" > /dev/null; then
    PID=$(pgrep -f "ldapauth-mgt-boot")
    echo -e "${GREEN}发现 LdapAuth 进程: $PID${NC}"
    kill -15 $PID
    sleep 2
    
    if ! ps -p $PID > /dev/null 2>&1; then
        echo -e "${GREEN}✅ LdapAuth 已停止${NC}"
    else
        kill -9 $PID
        echo -e "${GREEN}✅ LdapAuth 已强制停止${NC}"
    fi
    exit 0
fi

echo -e "${YELLOW}⚠️  未发现运行中的 LdapAuth 进程${NC}"
