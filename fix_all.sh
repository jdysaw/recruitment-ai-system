#!/bin/bash
# ============================================================
# 新蜂商城 - 一键修复脚本（图片 + 首页商品同步）
# 适用于宝塔面板 + Nginx 部署环境
# 使用方法: 在服务器上运行 sudo bash fix_all.sh
# ============================================================

set -e

echo "========================================="
echo "  新蜂商城 - 一键修复"
echo "  (图片显示 + 首页商品同步)"
echo "========================================="

PROJECT_DIR="/www/wwwroot/newbee-mall"
ADMIN_DIR="$PROJECT_DIR/vue3-admin"
H5_DIR="$PROJECT_DIR/newbee-mall-vue3-app"
NGINX_CONF_DIR="/www/server/panel/vhost/nginx"

# ---------- 1. 检查环境 ----------
echo ""
echo ">>> [1/6] 检查环境..."

if [ ! -d "$PROJECT_DIR" ]; then
    echo " 项目目录不存在: $PROJECT_DIR"
    exit 1
fi
echo "  ✅ 项目目录: $PROJECT_DIR"

if ! command -v nginx &> /dev/null; then
    echo "❌ Nginx 未安装"
    exit 1
fi
echo "  ✅ Nginx 已安装: $(nginx -v 2>&1)"

# ---------- 2. 检查并修复 Nginx 配置 ----------
echo ""
echo ">>> [2/6] 检查并修复 Nginx 配置..."

NGINX_CONF=""
if [ -d "$NGINX_CONF_DIR" ]; then
    for conf in "$NGINX_CONF_DIR"/*.conf; do
        if [ -f "$conf" ]; then
            NGINX_CONF="$conf"
            break
        fi
    done
fi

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
else
    echo "  ⚠️  未找到现有配置，将创建新配置"
fi

# 需要确保的代理配置
MISSING_PROXIES=""

# 检查 /api/ 代理（用户端首页必须）
if [ -n "$NGINX_CONF" ] && [ -f "$NGINX_CONF" ]; then
    if ! grep -q "location /api/" "$NGINX_CONF"; then
        MISSING_PROXIES="$MISSING_PROXIES /api/"
    fi
    if ! grep -q "location /manage-api/" "$NGINX_CONF"; then
        MISSING_PROXIES="$MISSING_PROXIES /manage-api/"
    fi
fi

if [ -n "$MISSING_PROXIES" ]; then
    echo "  ⚠️  缺少代理配置:$MISSING_PROXIES"

    # 创建新配置覆盖
    cat > "${NGINX_CONF:-/etc/nginx/conf.d/newbee-mall.conf}" << 'NGINX_EOF'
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

    # 用户端API代理（首页数据、商品搜索、商品详情）
    location /api/ {
        proxy_pass http://127.0.0.1:28019/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 120s;
        proxy_send_timeout 60s;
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

    # 图片代理
    location /goods-img/ {
        proxy_pass http://127.0.0.1:28019/goods-img/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /upload/ {
        proxy_pass http://127.0.0.1:28019/upload/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        client_max_body_size 10m;
    }

    gzip on;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript image/svg+xml;

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 7d;
        add_header Cache-Control "public, immutable";
    }
}
NGINX_EOF
    echo "  ✅ Nginx 配置已更新"
    NGINX_CONF="${NGINX_CONF:-/etc/nginx/conf.d/newbee-mall.conf}"
else
    echo "  ✅ 代理配置已完整"
fi

# ---------- 3. 检查后端服务 ----------
echo ""
echo ">>> [3/6] 检查后端服务..."

BACKEND_OK=false
if curl -s -o /dev/null -w "%{http_code}" http://localhost:28019/manage-api/v1/indexConfigs?configType=3\&pageNumber=1\&pageSize=1 2>/dev/null | grep -qE "200|401|403"; then
    echo "  ✅ 后端服务运行正常 (端口 28019)"
    BACKEND_OK=true
else
    echo "  ⚠️  后端服务未响应，尝试启动..."
    JAR_FILE="$PROJECT_DIR/newbee-mall-api-3.0.0-SNAPSHOT.jar"
    if [ -f "$JAR_FILE" ]; then
        pkill -f "newbee-mall-api" 2>/dev/null || true
        sleep 2
        nohup java -jar -Xms256m -Xmx1024m "$JAR_FILE" > "$PROJECT_DIR/app.log" 2>&1 &
        echo "  等待后端启动..."
        sleep 15
        if curl -s -o /dev/null -w "%{http_code}" http://localhost:28019/manage-api/v1/indexConfigs?configType=3\&pageNumber=1\&pageSize=1 2>/dev/null | grep -qE "200|401|403"; then
            echo "  ✅ 后端服务启动成功"
            BACKEND_OK=true
        else
            echo "  ❌ 后端服务启动失败"
            tail -20 "$PROJECT_DIR/app.log" 2>/dev/null
        fi
    else
        echo "  ❌ JAR 文件不存在: $JAR_FILE"
    fi
fi

# ---------- 4. 验证首页API ----------
echo ""
echo ">>> [4/6] 验证用户端首页API..."

# 通过 nginx 访问首页API
HOME_API_CODE=$(curl -s -o /tmp/home_api_response.json -w "%{http_code}" http://localhost/api/v1/index-infos 2>/dev/null)
if [ "$HOME_API_CODE" = "200" ]; then
    echo "  ✅ 首页API通过nginx访问正常 (HTTP $HOME_API_CODE)"
    # 检查返回数据
    HOT_COUNT=$(grep -o '"hotGoodses"' /tmp/home_api_response.json | wc -l)
    if [ "$HOT_COUNT" -gt 0 ]; then
        echo "  ✅ 首页数据包含 hotGoodses/newGoodses/recommendGoodses"
    fi
else
    echo "   首页API访问失败 (HTTP $HOME_API_CODE)"
    echo "  这说明 nginx 没有正确代理 /api/ 到后端"
    echo "  请检查 nginx 配置中是否有 location /api/ 块"
fi

# ---------- 5. 检查前端文件 ----------
echo ""
echo ">>> [5/6] 检查前端文件..."

if [ -d "$ADMIN_DIR/dist" ] && [ -f "$ADMIN_DIR/dist/index.html" ]; then
    echo "  ✅ 管理后台前端文件存在"
else
    echo "  ❌ 管理后台 dist 不存在，请在本地执行: cd vue3-admin && npm run build:release"
    echo "     然后上传 dist/ 到 $ADMIN_DIR/"
fi

if [ -d "$H5_DIR/dist" ] && [ -f "$H5_DIR/dist/index.html" ]; then
    echo "  ✅ H5商城前端文件存在"
else
    echo "  ️  H5商城 dist 不存在"
fi

# ---------- 6. 重载 Nginx ----------
echo ""
echo ">>> [6/6] 重载 Nginx..."

nginx -t 2>&1
if [ $? -eq 0 ]; then
    systemctl reload nginx 2>/dev/null || nginx -s reload 2>/dev/null || service nginx reload 2>/dev/null || true
    echo "  ✅ Nginx 已重载"
else
    echo "  ❌ Nginx 配置有错误"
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
echo "  1. 浏览器清除缓存 (Ctrl+Shift+Delete)"
echo "  2. 硬刷新 (Ctrl+Shift+R)"
echo "  3. 打开 H5商城首页，检查是否显示商品"
echo ""
echo "  调试命令："
echo "  # 直接测试后端API"
echo "  curl http://localhost:28019/api/v1/index-infos | head -c 200"
echo "  # 通过nginx测试"
echo "  curl http://localhost/api/v1/index-infos | head -c 200"
echo "  # 查看nginx错误日志"
echo "  tail -20 /www/wwwlogs/*.error.log"
echo "========================================="
