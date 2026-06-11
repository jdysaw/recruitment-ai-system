#!/bin/bash

# 云服务器修复脚本
# 在服务器上执行: bash <(curl -s https://raw.githubusercontent.com/your-repo/cloud_fix_script.sh)

echo "=== 开始修复云服务器上的商城项目 ==="

# 1. 停止现有服务
echo "1. 停止现有服务..."
pkill -f newbee-mall-api
sleep 3

# 2. 备份当前版本
echo "2. 备份当前版本..."
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/opt/newbee-mall-backup/backup_$TIMESTAMP"
if [ -d "/opt/newbee-mall" ]; then
    cp -r /opt/newbee-mall "$BACKUP_DIR"
    echo "已备份到: $BACKUP_DIR"
fi

# 3. 创建目录结构
echo "3. 创建目录结构..."
mkdir -p /opt/newbee-mall/logs
mkdir -p /opt/newbee-mall/static
mkdir -p /tmp/deploy

# 4. 上传新文件（这里需要手动上传或使用wget）
echo "4. 准备新文件..."
# 你需要将以下文件上传到服务器的 /tmp/deploy/ 目录：
# - newbee-mall-api-3.0.0-SNAPSHOT.jar
# - 前端静态文件（整个dist目录内容）

# 5. 部署新文件
echo "5. 部署新文件..."
if [ -f "/tmp/deploy/newbee-mall-api-3.0.0-SNAPSHOT.jar" ]; then
    cp /tmp/deploy/newbee-mall-api-3.0.0-SNAPSHOT.jar /opt/newbee-mall/
else
    echo "错误：未找到 JAR 文件，请先上传"
    exit 1
fi

if [ -d "/tmp/deploy/static" ]; then
    rm -rf /opt/newbee-mall/static/*
    cp -r /tmp/deploy/static/* /opt/newbee-mall/static/
else
    echo "错误：未找到前端静态文件，请先上传"
    exit 1
fi

# 6. 创建配置文件
echo "6. 创建配置文件..."
cat > /opt/newbee-mall/application.properties << EOF
server.port=28019
spring.datasource.name=newbee-mall-datasource
spring.datasource.driverClassName=com.mysql.cj.jdbc.Driver
spring.datasource.url=jdbc:mysql://localhost:3306/newbee_mall_db_v2?useUnicode=true&serverTimezone=Asia/Shanghai&characterEncoding=utf8&autoReconnect=true&useSSL=false&allowMultiQueries=true
spring.datasource.username=root
spring.datasource.password=123456
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.maximum-pool-size=15
spring.datasource.hikari.auto-commit=true
spring.datasource.hikari.idle-timeout=30000
spring.datasource.hikari.pool-name=hikariCP
spring.datasource.hikari.max-lifetime=600000
spring.datasource.hikari.connection-timeout=30000
spring.datasource.hikari.connection-test-query=SELECT 1
mybatis.mapper-locations=classpath:mapper/*Mapper.xml
server.compression.enabled=true
server.compression.mime-types=application/json,application/xml,text/html,text/xml,text/plain,application/javascript,text/css
server.compression.min-response-size=1024
spring.resources.cache.cachecontrol.max-age=3600
spring.resources.cache.cachecontrol.cache-public=true
EOF

# 7. 创建启动脚本
echo "7. 创建启动脚本..."
cat > /opt/newbee-mall/start.sh << EOF
#!/bin/bash
echo "启动新bee商城API..."
nohup java -Xms256m -Xmx1024m -jar /opt/newbee-mall/newbee-mall-api-3.0.0-SNAPSHOT.jar > /opt/newbee-mall/logs/stdout.log 2>&1 &
echo "服务启动完成"
EOF

chmod +x /opt/newbee-mall/start.sh

# 8. 启动服务
echo "8. 启动服务..."
cd /opt/newbee-mall
./start.sh

# 9. 检查服务状态
echo "9. 检查服务状态..."
sleep 5
if pgrep -f "newbee-mall-api" > /dev/null; then
    echo "✓ 服务已成功启动"
else
    echo "✗ 服务启动失败，请检查日志："
    tail -n 20 /opt/newbee-mall/logs/stdout.log
fi

# 10. 检查端口
echo "10. 检查端口..."
if netstat -tlnp | grep -q ":28019"; then
    echo "✓ 端口28019已监听"
else
    echo "✗ 端口28019未监听"
fi

echo ""
echo "=== 修复完成 ==="
echo "前端访问地址: http://118.31.42.128"
echo "后端API地址: http://118.31.42.128:28019/manage-api"
echo "管理后台地址: http://118.31.42.128/login"
echo ""
echo "默认登录信息:"
echo "用户名: admin"
echo "密码: newbee123"