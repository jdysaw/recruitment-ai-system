#!/bin/bash

# 启动应用脚本
# 使用说明：
# 1. 将此脚本上传到云服务器的应用目录
# 2. 或者通过SSH执行: ssh user@server "cd /path/to/app && ./start-app.sh"

# 应用目录 - 根据实际情况修改
APP_DIR="/opt/newbee-mall"
APP_JAR="newbee-mall-api.jar"
JAVA_OPTS="-Xms512m -Xmx1024m"
JAR_OPTS="-Dspring.profiles.active=prod"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== 启动商城应用 ===${NC}"

# 检查应用目录
if [ ! -d "$APP_DIR" ]; then
    echo -e "${RED}错误: 应用目录不存在: $APP_DIR${NC}"
    exit 1
fi

cd "$APP_DIR"

# 检查JAR文件
if [ ! -f "$APP_JAR" ]; then
    echo -e "${RED}错误: JAR文件不存在: $APP_JAR${NC}"
    exit 1
fi

# 检查Java是否已安装
if ! command -v java &> /dev/null; then
    echo -e "${RED}错误: Java未安装${NC}"
    exit 1
fi

# 获取Java版本
JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d'.' -f1)
if [ "$JAVA_VERSION" -lt 11 ]; then
    echo -e "${RED}错误: 需要Java 11或更高版本${NC}"
    exit 1
fi

# 检查端口是否被占用
PORT=28019
if netstat -tlnp 2>/dev/null | grep -q ":$PORT "; then
    echo -e "${YELLOW}警告: 端口 $PORT 已被占用${NC}"
    echo "正在查找占用端口的进程..."
    netstat -tlnp 2>/dev/null | grep ":$PORT "
    echo -e "${RED}请先停止占用端口的进程${NC}"
    exit 1
fi

# 设置环境变量
export JAVA_HOME=${JAVA_HOME:-$(dirname $(dirname $(readlink -f $(which java))))}
export PATH=$JAVA_HOME/bin:$PATH

# 停止旧应用
echo "正在停止旧的应用..."
./stop-app.sh 2>/dev/null || true

# 等待一下
sleep 2

# 清理旧日志
if [ -f "app.log" ]; then
    mv app.log app.log.backup.$(date +%Y%m%d_%H%M%S)
fi

echo "启动应用..."
echo "Java版本: $(java -version 2>&1 | head -n 1)"
echo "JAR文件: $(pwd)/$APP_JAR"
echo "Java选项: $JAVA_OPTS $JAR_OPTS"

# 启动应用
nohup java $JAVA_OPTS $JAR_OPTS -jar $APP_JAR > app.log 2>&1 &
APP_PID=$!

echo "应用启动中..."
echo "进程ID: $APP_PID"
echo "日志文件: $(pwd)/app.log"

# 等待应用启动
sleep 10

# 检查应用是否启动成功
if pgrep -f "$APP_JAR" > /dev/null; then
    echo -e "${GREEN}✓ 应用启动成功${NC}"
    echo "应用监听端口: $PORT"

    # 显示应用状态
    echo ""
    echo "应用状态信息："
    echo "进程状态: $(ps -p $APP_PID -o pid,ppid,cmd --no-headers 2>/dev/null || echo '进程信息获取失败')"

    # 等待服务启动
    sleep 5

    # 检查端口是否正常监听
    if netstat -tlnp 2>/dev/null | grep -q ":$PORT "; then
        echo "端口 $PORT 监听正常"
    else
        echo -e "${YELLOW}警告: 端口 $PORT 似乎未正常监听${NC}"
    fi

    # 显示最近的日志
    echo ""
    echo "应用日志（最近10行）："
    tail -n 10 app.log

    echo ""
    echo "应用启动完成！"
    echo ""
    echo "API端点："
    echo "- 后台管理: http://$(hostname -I | awk '{print $1}'):28019/manage-api/v1"
    echo "- Swagger文档: http://$(hostname -I | awk '{print $1}'):28019/swagger-ui.html (生产环境已禁用)"

else
    echo -e "${RED}✗ 应用启动失败${NC}"
    echo ""
    echo "错误日志："
    tail -n 20 app.log
    exit 1
fi