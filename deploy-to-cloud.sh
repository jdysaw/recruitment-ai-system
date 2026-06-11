#!/bin/bash

# 部署脚本 - 将商城应用部署到云服务器
# 使用说明：
# 1. 确保已配置SSH密钥或密码
# 2. 修改以下变量为您的实际值
# 3. 运行脚本: ./deploy-to-cloud.sh

# 配置参数
# 云服务器信息
CLOUD_HOST="your-server-ip"  # 替换为您的云服务器IP
CLOUD_USER="your-username"    # 替换为您的SSH用户名
CLOUD_PORT="22"              # SSH端口，默认22

# 应用目录
APP_DIR="/opt/newbee-mall"   # 云服务器上的应用目录
BACKUP_DIR="/opt/newbee-mall-backup" # 备份目录

# 数据库配置（生产环境）
DB_HOST="your-db-host"       # 数据库主机
DB_PORT="3306"               # 数据库端口
DB_USER="your-db-user"       # 数据库用户名
DB_NAME="newbee_mall_db_v2"  # 数据库名
DB_PASSWORD_ENV="DB_PASSWORD" # 环境变量名，用于数据库密码

# 文件路径
PROJECT_DIR="$(cd "$(dirname "$0")/newbee-mall-project/newbee-mall-api" && pwd)"
JAR_FILE="$PROJECT_DIR/target/newbee-mall-api-3.0.0-SNAPSHOT.jar"
DEPLOY_SCRIPT_DIR="$(dirname "$0")"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== NEWBEE商城云服务器部署脚本 ===${NC}"
echo ""

# 检查JAR文件是否存在
if [ ! -f "$JAR_FILE" ]; then
    echo -e "${RED}错误: JAR文件不存在: $JAR_FILE${NC}"
    echo "请先编译项目: mvn clean package -DskipTests"
    exit 1
fi

echo -e "${GREEN}✓ JAR文件存在: $JAR_FILE${NC}"

# 检查SSH连接
echo -e "${YELLOW}正在测试SSH连接...${NC}"
ssh -p "$CLOUD_PORT" "$CLOUD_USER@$CLOUD_HOST" "echo 'SSH连接成功'" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}错误: 无法连接到云服务器${NC}"
    echo "请检查: "
    echo "1. 云服务器IP地址: $CLOUD_HOST"
    echo "2. SSH端口: $CLOUD_PORT"
    echo "3. 用户名: $CLOUD_USER"
    echo "4. 是否配置了SSH密钥或密码"
    exit 1
fi

echo -e "${GREEN}✓ SSH连接成功${NC}"

# 1. 在云服务器上创建备份
echo ""
echo -e "${YELLOW}=== 1. 创建应用备份 ===${NC}"
ssh -p "$CLOUD_PORT" "$CLOUD_USER@$CLOUD_HOST" "
    # 创建备份目录
    mkdir -p $BACKUP_DIR/$(date +%Y%m%d_%H%M%S)

    # 停止当前应用
    if [ -f $APP_DIR/stop.sh ]; then
        $APP_DIR/stop.sh
    fi

    # 备份现有文件
    if [ -f $APP_DIR/newbee-mall-api.jar ]; then
        cp $APP_DIR/newbee-mall-api.jar $BACKUP_DIR/$(date +%Y%m%d_%H%M%S)/
    fi
    if [ -f $APP_DIR/application-prod.properties ]; then
        cp $APP_DIR/application-prod.properties $BACKUP_DIR/$(date +%Y%m%d_%H%M%S)/
    fi

    # 备份数据库
    mysqldump -h$DB_HOST -P$DB_PORT -u$DB_USER -p$DB_NAME > $BACKUP_DIR/$(date +%Y%m%d_%H%M%S)/database_backup.sql 2>/dev/null
    if [ $? -ne 0 ]; then
        echo '数据库备份失败，请检查数据库配置'
    fi
"

# 2. 上传文件到云服务器
echo ""
echo -e "${YELLOW}=== 2. 上传应用文件 ===${NC}"
# 创建临时目录
TEMP_DIR="/tmp/newbee-mall-deploy-$$"
mkdir -p "$TEMP_DIR"

# 复制JAR文件和配置文件
cp "$JAR_FILE" "$TEMP_DIR/newbee-mall-api.jar"
cp "$DEPLOY_SCRIPT_DIR/application-prod.properties" "$TEMP_DIR/application-prod.properties"

# 上传文件
scp -P "$CLOUD_PORT" -r "$TEMP_DIR" "$CLOUD_USER@$CLOUD_HOST:$APP_DIR"

# 清理临时文件
rm -rf "$TEMP_DIR"

# 3. 在云服务器上部署
echo ""
echo -e "${YELLOW}=== 3. 部署到云服务器 ===${NC}"
ssh -p "$CLOUD_PORT" "$CLOUD_USER@$CLOUD_HOST" "
    cd $APP_DIR

    # 设置权限
    chmod +x *.sh 2>/dev/null

    # 创建启动脚本
    cat > start.sh << 'EOF'
#!/bin/bash
# 设置环境变量
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH
export DB_PASSWORD=$DB_PASSWORD_ENV

# 启动应用
nohup java -jar -Xms512m -Xmx1024m -Dspring.profiles.active=prod newbee-mall-api.jar > app.log 2>&1 &
echo "应用启动中..."
sleep 5
if pgrep -f "newbee-mall-api.jar" > /dev/null; then
    echo "应用启动成功"
    echo "进程ID: \$(pgrep -f 'newbee-mall-api.jar')"
else
    echo "应用启动失败"
    tail -20 app.log
fi
EOF

    chmod +x start.sh

    # 停止旧应用
    ./stop.sh 2>/dev/null || true

    # 启动新应用
    ./start.sh

    # 等待应用启动
    sleep 10

    # 检查应用状态
    if pgrep -f "newbee-mall-api.jar" > /dev/null; then
        echo -e "${GREEN}✓ 应用启动成功${NC}"
    else
        echo -e "${RED}✗ 应用启动失败${NC}"
        tail -20 app.log
    fi
"

# 4. 验证部署
echo ""
echo -e "${YELLOW}=== 4. 验证部署结果 ===${NC}"
sleep 5

# 检查应用状态
ssh -p "$CLOUD_PORT" "$CLOUD_USER@$CLOUD_HOST" "
    echo '应用进程状态:'
    ps aux | grep 'newbee-mall-api.jar' | grep -v grep

    echo ''
    echo '应用日志（最后10行）:'
    tail -n 10 app.log 2>/dev/null || echo '日志文件不存在'

    echo ''
    echo '检查端口28019:'
    netstat -tlnp 2>/dev/null | grep 28019 || echo '端口未监听'
"

# 5. 显示完成信息
echo ""
echo -e "${GREEN}=== 部署完成 ===${NC}"
echo ""
echo "部署信息："
echo "- 云服务器: $CLOUD_HOST:$CLOUD_PORT"
echo "- 应用目录: $APP_DIR"
echo "- 应用端口: 28019"
echo ""
echo "管理命令："
echo "- 查看日志: tail -f $APP_DIR/app.log"
echo "- 停止应用: $APP_DIR/stop.sh"
echo "- 启动应用: $APP_DIR/start.sh"
echo ""
echo "图片功能说明："
echo "- 单图上传: POST /manage-api/v1/upload/file"
echo "- 多图上传: POST /manage-api/v1/upload/files"
echo "- 删除单个图片: DELETE /manage-api/v1/delete/file/{fileId}"
echo "- 批量删除图片: DELETE /manage-api/v1/delete/files"
echo ""
echo -e "${YELLOW}请确保云服务器环境已配置：${NC}"
echo "1. Java 11+ 已安装"
echo "2. MySQL 数据库已配置"
echo "3. 数据库密码已设置为环境变量 $DB_PASSWORD_ENV"