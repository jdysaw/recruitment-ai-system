#!/bin/bash

# 停止应用脚本
# 使用说明：
# 1. 将此脚本上传到云服务器的应用目录
# 2. 或者通过SSH执行: ssh user@server "cd /path/to/app && ./stop-app.sh"

# 应用目录 - 根据实际情况修改
APP_DIR="/opt/newbee-mall"
APP_JAR="newbee-mall-api.jar"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}=== 停止商城应用 ===${NC}"

# 检查应用目录
if [ ! -d "$APP_DIR" ]; then
    echo -e "${RED}错误: 应用目录不存在: $APP_DIR${NC}"
    exit 1
fi

cd "$APP_DIR"

# 查找Java进程
PID=$(pgrep -f "$APP_JAR")

if [ -z "$PID" ]; then
    echo -e "${YELLOW}应用未运行${NC}"
else
    echo -e "${YELLOW}找到应用进程 (PID: $PID)${NC}"

    # 优雅停止
    echo "正在停止应用..."
    kill -15 $PID

    # 等待进程退出
    for i in {1..30}; do
        if ! kill -0 $PID 2>/dev/null; then
            echo -e "${GREEN}✓ 应用已停止${NC}"
            break
        fi
        sleep 1
    done

    # 如果进程仍在运行，强制杀死
    if kill -0 $PID 2>/dev/null; then
        echo -e "${RED}应用未响应，强制停止中...${NC}"
        kill -9 $PID
        sleep 2
    fi

    # 确认进程已停止
    if ! pgrep -f "$APP_JAR" > /dev/null; then
        echo -e "${GREEN}✓ 应用已成功停止${NC}"
    else
        echo -e "${RED}✗ 应用停止失败${NC}"
    fi
fi

# 清理日志文件
if [ -f "app.log" ] && [ -s "app.log" ]; then
    # 保留最近100行日志
    tail -n 100 app.log > app.log.tmp 2>/dev/null
    mv app.log.tmp app.log 2>/dev/null
    echo "日志文件已清理，保留最近100行"
fi

echo ""
echo "停止操作完成"