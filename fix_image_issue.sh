#!/bin/bash
# ============================================================
# 新蜂商城 - 图片显示问题一键修复脚本
# 适用于宝塔面板 + Nginx 部署环境
# 使用方法: 在服务器上运行 sudo bash fix_image_issue.sh
# ============================================================

set -e

echo "========================================="
echo "  新蜂商城 - 图片显示问题修复"
echo "========================================="

PROJECT_DIR="/www/wwwroot/newbee-mall"
ADMIN_DIR="$PROJECT_DIR/vue3-admin"
API_DIR="$PROJECT_DIR/newbee-mall-api"
H5_DIR="$PROJECT_DIR/newbee-mall-vue3-app"
NGINX_CONF_DIR="/www/server/panel/vhost/nginx"

# ---------- 1. 检查环境 ----------
echo ""
echo ">>> [1/5] 检查环境..."

if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ 项目目录不存在: $PROJECT_DIR"
    echo "   请确认项目部署路径"
    exit 1
fi
echo "  ✅ 项目目录: $PROJECT_DIR"

if [ ! -d "$ADMIN_DIR" ]; then
    echo "❌ 管理后台目录不存在: $ADMIN_DIR"
    exit 1
fi
echo "  ✅ 管理后台目录存在"

# 检查 nginx
if ! command -v nginx &> /dev/null; then
    echo "❌ Nginx 未安装"
    exit 1
fi
echo "  ✅ Nginx 已安装: $(nginx -v 2>&1)"

# ---------- 2. 检查并修复 Nginx 配置 ----------
echo ""
echo ">>> [2/5] 检查并修复 Nginx 配置..."

# 查找 nginx 配置文件位置
NGINX_CONF=""
if [ -d "$NGINX_CONF_DIR" ]; then
    # 宝塔面板的 nginx 配置目录
    for conf in "$NGINX_CONF_DIR"/*.conf; do
        if [ -f "$conf" ]; then
            NGINX_CONF="$conf"
            break
        fi
    done
fi

# 如果宝塔目录没找到，尝试其他常见位置
if [ -z "$NGINX_CONF" ] || [ ! -f "$NGINX_CONF" ]; then
    for conf in /etc/nginx/conf.d/*.conf /etc/nginx/sites-enabled/*.conf; do
        if [ -f "$conf" ]; then
            if grep -q "newbee\|28019\|manage-api" "$conf" 2>/dev/null; then
                NGINX_CONF="$conf"
                break
            fi
        fi
    done
fi

if [ -n "$NGINX_CONF" ] && [ -f "$NGINX_CONF" ]; then
    echo "  找到 nginx 配置文件: $NGINX_CONF"

    # 检查是否有 /manage-api 代理配置
    if grep -q "location /manage-api" "$NGINX_CONF"; then
        echo "  ✅ /manage-api 代理配置已存在"
    else
        echo "  ⚠️  /manage-api 代理配置缺失，正在添加..."

        # 在最后一个 } 之前插入代理配置
        cat > /tmp/manage-api-proxy.conf << 'PROXY_EOF'

    # 管理后台API代理 - /manage-api/v1 转发到后端
    location /manage-api/ {
        proxy_pass http://127.0.0.1:28019/manage-api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 120s;
        proxy_send_timeout 60s;
        client_max_body_size 10m;
    }

    # 商品图片代理
    location /goods-img/ {
        proxy_pass http://127.0.0.1:28019/goods-img/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # 上传文件代理
    location /upload/ {
        proxy_pass http://127.0.0.1:28019/upload/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        client_max_body_size 10m;
    }
PROXY_EOF

        # 在 server 块的最后一个 } 前插入
        sed -i '/^}$/e cat /tmp/manage-api-proxy.conf' "$NGINX_CONF"
        echo "  ✅ /manage-api 代理配置已添加"
    fi

    # 检查前端静态文件路径是否正确
    echo ""
    echo "  检查前端部署路径..."

    # 检查是否有 /admin 路径配置
    if grep -q "location /admin" "$NGINX_CONF"; then
        ADMIN_PATH=$(grep -A3 "location /admin" "$NGINX_CONF" | grep -E "root|alias" | head -1 | awk '{print $2}' | tr -d ';')
        echo "  管理后台路径: $ADMIN_PATH"
        if [ -n "$ADMIN_PATH" ] && [ ! -d "$ADMIN_PATH" ]; then
            echo "  ⚠️  路径不存在，尝试修复..."
            # 尝试设置为正确路径
            sed -i "s|${ADMIN_PATH}|${ADMIN_DIR}/dist|g" "$NGINX_CONF"
            echo "  ✅ 已修正为: ${ADMIN_DIR}/dist"
        fi
    else
        echo "  ⚠️  /admin 路径未配置，正在添加..."
        cat > /tmp/admin-location.conf << 'ADMIN_EOF'

    # 管理后台
    location /admin/ {
        alias /www/wwwroot/newbee-mall/vue3-admin/dist/;
        index index.html;
        try_files $uri $uri/ /admin/index.html;
    }
ADMIN_EOF
        sed -i '/^}$/e cat /tmp/admin-location.conf' "$NGINX_CONF"
        echo "  ✅ /admin 路径配置已添加"
    fi

else
    echo "  ⚠️  未找到现有 nginx 配置，创建新配置..."

    cat > /etc/nginx/conf.d/newbee-mall.conf << 'NGINX_EOF'
server {
    listen 80;
    server_name 118.31.42.128;

    # 管理后台
    location /admin/ {
        alias /www/wwwroot/newbee-mall/vue3-admin/dist/;
        index index.html;
        try_files $uri $uri/ /admin/index.html;
    }

    # H5商城
    location / {
        root /www/wwwroot/newbee-mall/newbee-mall-vue3-app/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # 管理后台API代理
    location /manage-api/ {
        proxy_pass http://127.0.0.1:28019/manage-api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 120s;
        proxy_send_timeout 60s;
        client_max_body_size 10m;
    }

    # H5商城API代理
    location /api/ {
        proxy_pass http://127.0.0.1:28019/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 商品图片代理
    location /goods-img/ {
        proxy_pass http://127.0.0.1:28019/goods-img/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # 上传文件代理
    location /upload/ {
        proxy_pass http://127.0.0.1:28019/upload/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        client_max_body_size 10m;
    }

    # gzip
    gzip on;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript image/svg+xml;

    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 7d;
        add_header Cache-Control "public, immutable";
    }
}
NGINX_EOF
    echo "  ✅ 新 nginx 配置已创建: /etc/nginx/conf.d/newbee-mall.conf"
    NGINX_CONF="/etc/nginx/conf.d/newbee-mall.conf"
fi

# ---------- 3. 检查后端服务 ----------
echo ""
echo ">>> [3/5] 检查后端服务..."

if curl -s -o /dev/null -w "%{http_code}" http://localhost:28019/manage-api/v1/index-configs 2>/dev/null | grep -q "200\|401"; then
    echo "  ✅ 后端服务运行正常 (端口 28019)"
else
    echo "  ⚠️  后端服务可能未启动，尝试启动..."

    JAR_FILE="$PROJECT_DIR/newbee-mall-api-3.0.0-SNAPSHOT.jar"
    if [ -f "$JAR_FILE" ]; then
        # 停止旧进程
        pkill -f "newbee-mall-api" 2>/dev/null || true
        sleep 2

        # 启动新进程
        nohup java -jar -Xms256m -Xmx1024m "$JAR_FILE" > "$PROJECT_DIR/app.log" 2>&1 &
        echo "  等待后端启动..."
        sleep 10

        if curl -s -o /dev/null -w "%{http_code}" http://localhost:28019/manage-api/v1/index-configs 2>/dev/null | grep -q "200\|401"; then
            echo "  ✅ 后端服务启动成功"
        else
            echo "  ❌ 后端服务启动失败，请检查日志: $PROJECT_DIR/app.log"
        fi
    else
        echo "  ❌ JAR 文件不存在: $JAR_FILE"
    fi
fi

# ---------- 4. 重新构建前端（如果本地代码已更新） ----------
echo ""
echo ">>> [4/5] 检查前端构建..."

# 检查是否有 dist 目录
if [ -d "$ADMIN_DIR/dist" ]; then
    echo "  ✅ 管理后台 dist 目录存在"
    echo "  ⚠️  如果需要应用代码修复，请在本地重新构建后上传 dist 目录"
    echo "     本地执行: cd vue3-admin && npm run build"
    echo "     然后上传 dist/ 到 $ADMIN_DIR/"
else
    echo "  ❌ dist 目录不存在"
    echo "  请在本地执行: cd vue3-admin && npm run build"
    echo "  然后上传 dist/ 到 $ADMIN_DIR/"
fi

# ---------- 5. 测试并重启 Nginx ----------
echo ""
echo ">>> [5/5] 测试并重启 Nginx..."

nginx -t
if [ $? -eq 0 ]; then
    echo "  ✅ Nginx 配置测试通过"

    # 宝塔面板重载 nginx
    if command -v bt &> /dev/null; then
        bt default 2>/dev/null || true
    fi

    systemctl reload nginx 2>/dev/null || nginx -s reload 2>/dev/null || service nginx reload 2>/dev/null || true
    echo "  ✅ Nginx 已重载"
else
    echo "  ❌ Nginx 配置有错误，请检查: $NGINX_CONF"
    exit 1
fi

# ---------- 完成 ----------
echo ""
echo "========================================="
echo "  ✅ 修复完成！"
echo "========================================="
echo ""
echo "  管理后台: http://118.31.42.128/admin/"
echo "  H5商城:   http://118.31.42.128/"
echo ""
echo "  验证步骤："
echo "  1. 清除浏览器缓存（Ctrl+Shift+Delete）"
echo "  2. 硬刷新页面（Ctrl+Shift+R）"
echo "  3. 访问管理后台，检查图片是否正常显示"
echo ""
echo "  如果图片仍不显示，请运行以下命令检查："
echo "  curl -I http://localhost:28019/manage-api/v1/db-file/1"
echo "  curl -I http://118.31.42.128/manage-api/v1/db-file/1"
echo ""
echo "  查看 nginx 错误日志："
echo "  tail -20 /www/wwwlogs/*.error.log"
echo "========================================="
