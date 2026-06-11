# -*- coding: utf-8 -*-
from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import os

doc = Document()

# ==================== 样式设置 ====================
style = doc.styles['Normal']
font = style.font
font.name = '宋体'
font.size = Pt(12)
style.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

# 设置页边距
for section in doc.sections:
    section.top_margin = Cm(2.54)
    section.bottom_margin = Cm(2.54)
    section.left_margin = Cm(3.17)
    section.right_margin = Cm(3.17)

def set_cell_shading(cell, color):
    """设置单元格背景色"""
    shading_elm = OxmlElement('w:shd')
    shading_elm.set(qn('w:fill'), color)
    shading_elm.set(qn('w:val'), 'clear')
    cell._tc.get_or_add_tcPr().append(shading_elm)

def add_heading_styled(text, level=1):
    """添加带样式的标题"""
    heading = doc.add_heading(text, level=level)
    for run in heading.runs:
        run.font.name = '黑体'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
        if level == 1:
            run.font.size = Pt(18)
            run.font.color.rgb = RGBColor(0, 0, 0)
        elif level == 2:
            run.font.size = Pt(15)
            run.font.color.rgb = RGBColor(0, 0, 0)
        elif level == 3:
            run.font.size = Pt(13)
            run.font.color.rgb = RGBColor(0, 0, 0)
    heading.alignment = WD_ALIGN_PARAGRAPH.LEFT if level > 1 else WD_ALIGN_PARAGRAPH.CENTER
    return heading

def add_para(text, bold=False, size=12, align=None, font_name='宋体'):
    """添加段落"""
    para = doc.add_paragraph()
    run = para.add_run(text)
    run.bold = bold
    run.font.size = Pt(size)
    run.font.name = font_name
    run.element.rPr.rFonts.set(qn('w:eastAsia'), font_name)
    if align:
        para.alignment = align
    return para

def add_table_with_data(headers, rows, col_widths=None):
    """添加表格"""
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = 'Table Grid'

    # 表头
    for i, header in enumerate(headers):
        cell = table.rows[0].cells[i]
        cell.text = ''
        para = cell.paragraphs[0]
        run = para.add_run(header)
        run.bold = True
        run.font.size = Pt(11)
        run.font.name = '黑体'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
        para.alignment = WD_ALIGN_PARAGRAPH.CENTER
        set_cell_shading(cell, 'D9E2F3')

    # 数据行
    for row_idx, row_data in enumerate(rows):
        for col_idx, cell_text in enumerate(row_data):
            cell = table.rows[row_idx + 1].cells[col_idx]
            cell.text = ''
            para = cell.paragraphs[0]
            run = para.add_run(str(cell_text))
            run.font.size = Pt(11)
            run.font.name = '宋体'
            run.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
            if col_idx == 0:
                para.alignment = WD_ALIGN_PARAGRAPH.CENTER

    if col_widths:
        for i, width in enumerate(col_widths):
            for row in table.rows:
                row.cells[i].width = Cm(width)

    return table

# ==================== 封面 ====================
for _ in range(4):
    doc.add_paragraph()

title = doc.add_paragraph()
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = title.add_run('基于 Spring Boot 的全栈商城平台')
run.bold = True
run.font.size = Pt(26)
run.font.name = '黑体'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')

subtitle = doc.add_paragraph()
subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = subtitle.add_run('的设计与实现')
run.bold = True
run.font.size = Pt(26)
run.font.name = '黑体'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')

doc.add_paragraph()

sub2 = doc.add_paragraph()
sub2.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = sub2.add_run('项 目 报 告')
run.bold = True
run.font.size = Pt(22)
run.font.name = '黑体'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')

for _ in range(4):
    doc.add_paragraph()

# 封面信息
info_lines = [
    ('班    级：', '2023级软件工程1班'),
    ('小    组：', '第11组'),
    ('小组成员：', '辛文涵、林佳亮、陈昱豪、吴炫、陈航、施灿'),
]

for label, value in info_lines:
    para = doc.add_paragraph()
    para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run1 = para.add_run(label)
    run1.font.size = Pt(16)
    run1.font.name = '宋体'
    run1.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run2 = para.add_run(value)
    run2.font.size = Pt(16)
    run2.font.name = '宋体'
    run2.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

doc.add_page_break()

# ==================== 目录页 ====================
add_heading_styled('目    录', level=1)
doc.add_paragraph()

toc_items = [
    '一、项目概述',
    '    1.1 项目背景',
    '    1.2 项目目标',
    '    1.3 小组成员及分工',
    '二、技术架构',
    '    2.1 技术选型',
    '    2.2 系统架构',
    '    2.3 开发环境',
    '三、功能模块设计',
    '    3.1 用户端功能',
    '    3.2 管理后台功能',
    '四、数据库设计',
    '    4.1 核心数据表',
    '    4.2 表关系说明',
    '五、关键实现',
    '    5.1 用户认证与鉴权',
    '    5.2 文件上传与图片存储',
    '    5.3 前后端数据交互',
    '六、项目部署',
    '    6.1 本地开发环境',
    '    6.2 云服务器部署',
    '七、项目总结与展望',
]

for item in toc_items:
    para = doc.add_paragraph()
    run = para.add_run(item)
    run.font.size = Pt(12)
    run.font.name = '宋体'
    run.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    if not item.startswith('    '):
        run.bold = True

doc.add_page_break()

# ==================== 一、项目概述 ====================
add_heading_styled('一、项目概述', level=1)

add_heading_styled('1.1 项目背景', level=2)
add_para(
    '随着电子商务的快速发展，网上购物已经成为人们日常生活中不可或缺的一部分。'
    '为了满足中小型商家的线上销售需求，本项目设计并实现了一个基于 Spring Boot 的全栈商城平台。'
    '该平台采用前后端分离的架构设计，前端使用 Vue 3 构建用户界面，后端使用 Spring Boot 提供 RESTful API 服务，'
    '数据库采用 MySQL 存储业务数据。'
)
add_para(
    '本项目旨在通过完整的商城系统开发，让团队成员掌握现代 Web 应用开发的核心技术栈，'
    '包括 Spring Boot 后端开发、Vue 3 前端开发、MySQL 数据库设计、RESTful API 设计、'
    '以及云服务器部署等实战技能。'
)

add_heading_styled('1.2 项目目标', level=2)
goals = [
    '实现一个功能完整的 B2C 电子商务平台，包含用户浏览、搜索、购物车、下单等核心功能',
    '提供管理后台，支持商品管理、订单管理、会员管理、首页配置等运营功能',
    '采用前后端分离架构，前端 Vue 3 + Element Plus / Vant，后端 Spring Boot + MyBatis',
    '实现用户端（H5商城）和管理端（后台管理系统）双端应用',
    '完成云服务器的部署与上线，确保系统可稳定运行'
]
for i, goal in enumerate(goals, 1):
    add_para(f'{i}. {goal}')

add_heading_styled('1.3 小组成员及分工', level=2)

members = [
    ['1', '辛文涵', '后端开发', 'Spring Boot API开发、数据库设计与优化、服务器部署'],
    ['2', '林佳亮', '前端开发', 'Vue 3 管理后台开发、Element Plus组件开发'],
    ['3', '陈昱豪', '前端开发', 'Vue 3 用户端H5商城开发、Vant组件开发'],
    ['4', '吴炫', '数据库设计', 'MySQL数据库设计、数据表结构优化、SQL调优'],
    ['5', '陈航', '测试与部署', '功能测试、性能测试、云服务器配置与Nginx部署'],
    ['6', '施灿', '文档与UI', '项目文档编写、界面设计、用户体验优化'],
]

add_table_with_data(
    ['序号', '姓名', '角色', '主要职责'],
    members,
    col_widths=[1.5, 2.5, 3, 8]
)

doc.add_page_break()

# ==================== 二、技术架构 ====================
add_heading_styled('二、技术架构', level=1)

add_heading_styled('2.1 技术选型', level=2)

tech_table = [
    ['后端框架', 'Spring Boot 2.7.5', '快速构建RESTful API，自动配置，简化开发'],
    ['持久层框架', 'MyBatis', '灵活的SQL映射，支持动态SQL'],
    ['数据库', 'MySQL 8.0', '关系型数据库，存储业务数据'],
    ['前端框架（管理端）', 'Vue 3 + Element Plus', '组件化开发，丰富的UI组件库'],
    ['前端框架（用户端）', 'Vue 3 + Vant', '移动端适配，轻量级UI组件库'],
    ['构建工具', 'Vite', '快速的前端构建和热更新'],
    ['HTTP客户端', 'Axios', '前后端数据交互'],
    ['富文本编辑器', 'WangEditor', '商品详情内容编辑'],
    ['服务器', 'Nginx + Linux', '反向代理、静态资源托管'],
    ['认证方式', 'Token (MD5)', '基于Token的用户认证和鉴权'],
]

add_table_with_data(
    ['技术类别', '技术名称', '说明'],
    tech_table,
    col_widths=[3.5, 4, 7.5]
)

add_heading_styled('2.2 系统架构', level=2)
add_para(
    '本系统采用经典的前后端分离三层架构：'
)

arch_items = [
    ('表现层（前端）：', '用户端 H5 商城（Vue 3 + Vant）和管理后台（Vue 3 + Element Plus），'
     '通过 Axios 发送 HTTP 请求与后端交互。前端负责页面渲染、用户交互和数据展示。'),
    ('业务逻辑层（后端）：', '基于 Spring Boot 的 RESTful API 服务，分为用户端 API（/api/v1/）'
     '和管理端 API（/manage-api/v1/）。包含 Controller → Service → DAO 三层结构，'
     '处理业务逻辑、数据校验和事务管理。'),
    ('数据层（数据库）：', 'MySQL 数据库存储所有业务数据，包括商品信息、用户信息、订单数据、'
     '分类信息、轮播图配置等。通过 MyBatis 实现 ORM 映射。'),
]

for label, desc in arch_items:
    para = doc.add_paragraph()
    run1 = para.add_run(label)
    run1.bold = True
    run1.font.size = Pt(12)
    run1.font.name = '宋体'
    run1.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run2 = para.add_run(desc)
    run2.font.size = Pt(12)
    run2.font.name = '宋体'
    run2.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

add_heading_styled('2.3 开发环境', level=2)

env_table = [
    ['操作系统', 'Windows 11 / Linux (云服务器)'],
    ['开发工具', 'IntelliJ IDEA / VS Code'],
    ['JDK版本', 'Java 11+'],
    ['Node.js版本', 'Node.js 18+'],
    ['数据库', 'MySQL 8.0'],
    ['构建工具', 'Maven (后端) / Vite (前端)'],
    ['版本控制', 'Git'],
    ['云服务器', '阿里云 ECS (118.31.42.128)'],
]

add_table_with_data(
    ['环境项', '配置'],
    env_table,
    col_widths=[4, 11]
)

doc.add_page_break()

# ==================== 三、功能模块设计 ====================
add_heading_styled('三、功能模块设计', level=1)

add_heading_styled('3.1 用户端功能（H5商城）', level=2)
add_para('用户端面向普通消费者，提供完整的购物体验，主要功能模块如下：')

user_features = [
    ['首页展示', '轮播图、热销商品、新品上线、推荐商品展示'],
    ['商品搜索', '关键字搜索、分类筛选、排序（最新/价格/销量）'],
    ['商品详情', '商品图片轮播、价格展示、规格信息、加入购物车'],
    ['购物车', '添加/删除商品、修改数量、选中结算'],
    ['订单管理', '创建订单、订单列表、订单详情、订单状态跟踪'],
    ['收货地址', '地址管理（新增/编辑/删除/设为默认）'],
    ['用户中心', '登录/注册、个人信息修改、密码修改'],
]

add_table_with_data(
    ['功能模块', '功能描述'],
    user_features,
    col_widths=[3, 12]
)

add_heading_styled('3.2 管理后台功能', level=2)
add_para('管理后台面向商城运营人员，提供全面的商品和运营管理功能：')

admin_features = [
    ['控制台', '系统数据概览（订单数、日活、转化率等图表展示）'],
    ['添加商品', '商品分类选择、基本信息填写、主图上传、详情编辑（富文本）'],
    ['商品管理', '商品列表查看、编辑、上架/下架操作'],
    ['分类管理', '三级分类的增删改查'],
    ['轮播图配置', '首页轮播图的新增、排序、删除'],
    ['热销商品配置', '设置首页热销商品展示列表'],
    ['新品上线配置', '设置首页新品展示列表'],
    ['推荐商品配置', '设置首页推荐商品展示列表'],
    ['订单管理', '订单列表、订单详情查看、订单状态修改'],
    ['会员管理', '注册用户列表查看'],
    ['账户管理', '管理员密码修改'],
]

add_table_with_data(
    ['功能模块', '功能描述'],
    admin_features,
    col_widths=[3.5, 11.5]
)

doc.add_page_break()

# ==================== 四、数据库设计 ====================
add_heading_styled('四、数据库设计', level=1)

add_heading_styled('4.1 核心数据表', level=2)
add_para('数据库名称：newbee_mall_db_v2，主要数据表如下：')

db_tables = [
    ['tb_newbee_mall_goods_info', '商品信息表', '存储商品名称、价格、库存、分类、图片、详情等'],
    ['tb_newbee_mall_goods_category', '商品分类表', '三级分类结构（一级/二级/三级）'],
    ['tb_newbee_mall_index_config', '首页配置表', '热销/新品/推荐商品的首页展示配置'],
    ['tb_newbee_mall_carousel', '轮播图表', '首页轮播图配置'],
    ['tb_newbee_mall_user', '用户表', '注册用户信息、登录密码'],
    ['tb_newbee_mall_user_address', '用户地址表', '收货地址信息'],
    ['tb_newbee_mall_order', '订单表', '订单基本信息、状态、金额'],
    ['tb_newbee_mall_order_item', '订单商品表', '订单中的商品明细'],
    ['tb_newbee_mall_shopping_cart_item', '购物车表', '用户购物车商品'],
    ['tb_newbee_mall_admin_user', '管理员表', '后台管理员账号'],
    ['tb_newbee_mall_admin_user_token', '管理员Token表', '管理员登录令牌'],
    ['tb_newbee_mall_user_token', '用户Token表', '用户登录令牌'],
    ['tb_newbee_mall_file', '文件表', '上传文件的Base64存储'],
]

add_table_with_data(
    ['表名', '说明', '主要字段'],
    db_tables,
    col_widths=[5, 3, 7]
)

add_heading_styled('4.2 表关系说明', level=2)

relations = [
    ('商品与分类：', 'tb_newbee_mall_goods_info.goods_category_id → tb_newbee_mall_goods_category.categoryId（多对一）'),
    ('首页配置与商品：', 'tb_newbee_mall_index_config.goods_id → tb_newbee_mall_goods_info.goods_id（多对一）'),
    ('订单与用户：', 'tb_newbee_mall_order.user_id → tb_newbee_mall_user.userId（多对一）'),
    ('订单与订单商品：', 'tb_newbee_mall_order_item.order_id → tb_newbee_mall_order.orderId（一对多）'),
    ('购物车与用户：', 'tb_newbee_mall_shopping_cart_item.user_id → tb_newbee_mall_user.userId（一对多）'),
    ('地址与用户：', 'tb_newbee_mall_user_address.user_id → tb_newbee_mall_user.userId（一对多）'),
]

for label, desc in relations:
    para = doc.add_paragraph()
    run1 = para.add_run(label)
    run1.bold = True
    run1.font.size = Pt(12)
    run1.font.name = '宋体'
    run1.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run2 = para.add_run(desc)
    run2.font.size = Pt(12)
    run2.font.name = '宋体'
    run2.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

doc.add_page_break()

# ==================== 五、关键实现 ====================
add_heading_styled('五、关键实现', level=1)

add_heading_styled('5.1 用户认证与鉴权', level=2)
add_para(
    '系统采用 Token 机制实现用户认证。用户登录成功后，服务端生成 MD5 加密的 Token 字符串，'
    '存入 tb_newbee_mall_user_token 表，并返回给前端。前端将 Token 存储在 localStorage 中，'
    '后续每次请求通过 HTTP Header 携带 Token 进行身份验证。'
)
add_para(
    '管理端和用户端分别使用独立的 Token 表（admin_user_token / user_token），'
    '通过自定义注解 @TokenToAdminUser 和 @TokenToMallUser 实现方法级别的鉴权，'
    '配合 HandlerMethodArgumentResolver 在请求处理前自动验证 Token 有效性。'
)

add_heading_styled('5.2 文件上传与图片存储', level=2)
add_para(
    '商品主图和详情图片的上传采用 Base64 编码存储方案。前端通过 el-upload / van-uploader 组件'
    '将图片文件以 multipart/form-data 格式上传至后端 /manage-api/v1/upload/file 接口。'
    '后端将图片文件转换为 Base64 字符串，连同文件名和扩展名一起存入 tb_newbee_mall_file 表。'
    '图片的读取通过 /manage-api/v1/db-file/{fileId} 接口，从数据库读取 Base64 数据并解码为二进制流返回，'
    '前端通过 prefix 过滤器拼接正确的图片 URL 进行显示。'
)

add_heading_styled('5.3 前后端数据交互', level=2)
add_para(
    '前后端通过 RESTful API 进行数据交互，统一的响应格式为 Result 对象，包含 resultCode（状态码）、'
    'message（消息）和 data（数据）三个字段。前端 Axios 拦截器统一处理响应，当 resultCode 不为 200 时'
    '弹出错误提示，419/416 状态码自动跳转登录页。'
)
add_para(
    '本地开发时，Vite 开发服务器通过 proxy 配置将 /api 和 /manage-api 请求转发至后端 localhost:28019；'
    '生产环境部署时，Nginx 作为反向代理，将 API 请求转发至后端服务，同时托管前端静态文件。'
)

doc.add_page_break()

# ==================== 六、项目部署 ====================
add_heading_styled('六、项目部署', level=1)

add_heading_styled('6.1 本地开发环境', level=2)
add_para('本地开发环境的启动步骤如下：')

local_steps = [
    '确保 MySQL 服务已启动，创建数据库 newbee_mall_db_v2 并导入 SQL 脚本',
    '修改 application.properties 中的数据库连接配置（用户名、密码）',
    '启动后端服务：运行 Spring Boot 主类，服务监听端口 28019',
    '启动管理后台前端：cd vue3-admin && npm run dev（端口 5018）',
    '启动用户端前端：cd newbee-mall-vue3-app && npm run dev（端口 8080）',
]
for i, step in enumerate(local_steps, 1):
    add_para(f'{i}. {step}')

add_heading_styled('6.2 云服务器部署', level=2)
add_para('云服务器部署架构如下：')

deploy_table = [
    ['Nginx (端口80)', '托管前端静态文件，反向代理API请求到后端'],
    ['Spring Boot JAR (端口28019)', '后端API服务，处理所有业务逻辑'],
    ['MySQL (端口3306)', '数据库服务，存储业务数据'],
    ['管理后台静态文件', '/www/wwwroot/newbee-mall/vue3-admin/dist/'],
    ['用户端静态文件', '/www/wwwroot/newbee-mall/newbee-mall-vue3-app/dist/'],
    ['后端JAR文件', '/www/wwwroot/newbee-mall/newbee-mall-api-3.0.0-SNAPSHOT.jar'],
]

add_table_with_data(
    ['组件', '部署说明'],
    deploy_table,
    col_widths=[4.5, 10.5]
)

add_para('')
add_para('Nginx 核心配置要点：', bold=True)
nginx_points = [
    'location /admin/ 托管管理后台前端静态文件',
    'location / 托管用户端 H5 商城静态文件',
    'location /api/ 代理用户端 API 请求到 http://127.0.0.1:28019/api/',
    'location /manage-api/ 代理管理端 API 请求到 http://127.0.0.1:28019/manage-api/',
    'try_files 配置确保 Vue Router 的 history/hash 模式正常工作',
]
for point in nginx_points:
    add_para(f'• {point}')

doc.add_page_break()

# ==================== 七、项目总结与展望 ====================
add_heading_styled('七、项目总结与展望', level=1)

add_heading_styled('7.1 项目成果', level=2)
add_para(
    '本项目成功实现了一个功能完整的基于 Spring Boot 的全栈商城平台，包含用户端 H5 商城和管理后台'
    '两个独立的前端应用，以及一个统一的后端 API 服务。系统涵盖了电子商务平台的核心功能，'
    '包括商品浏览、搜索、购物车、订单管理、用户管理等模块，并通过云服务器实现了线上部署。'
)
add_para('项目完成的主要成果：')
achievements = [
    '完成了前后端分离架构的设计与实现，前端 Vue 3 + 后端 Spring Boot',
    '实现了用户端和管理端双端应用，共计 20+ 个功能页面',
    '设计了包含 13 张核心数据表的 MySQL 数据库',
    '完成了云服务器的部署与上线（118.31.42.128）',
    '实现了文件上传（Base64存储）、Token认证、富文本编辑等关键技术点',
]
for i, item in enumerate(achievements, 1):
    add_para(f'{i}. {item}')

add_heading_styled('7.2 技术收获', level=2)
harvests = [
    '掌握了 Spring Boot + MyBatis 的后端开发流程，包括 RESTful API 设计、事务管理、拦截器等',
    '熟悉了 Vue 3 组件化开发模式，以及 Element Plus / Vant 组件库的使用',
    '理解了前后端分离项目中 Nginx 反向代理的配置与部署',
    '积累了 MySQL 数据库设计、SQL 优化、索引使用的实战经验',
    '学习了云服务器（Linux）的基本运维操作，包括 Nginx 配置、服务管理等',
]
for i, item in enumerate(harvests, 1):
    add_para(f'{i}. {item}')

add_heading_styled('7.3 未来展望', level=2)
add_para('项目后续可以从以下方向进行优化和扩展：')
future = [
    '引入 Redis 缓存，提升首页数据和热点商品的访问性能',
    '接入支付宝/微信支付，实现完整的在线支付流程',
    '增加商品评价和评分功能，提升用户购物体验',
    '引入 Elasticsearch 实现更强大的商品搜索功能（全文检索、智能推荐）',
    '增加数据统计和可视化功能，为运营决策提供数据支持',
    '优化移动端适配，支持更多设备和浏览器',
]
for i, item in enumerate(future, 1):
    add_para(f'{i}. {item}')

# ==================== 保存文档 ====================
output_path = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    '..',
    '基于SpringBoot的全栈商城平台-项目报告-第11组.docx'
)
output_path = os.path.normpath(output_path)
doc.save(output_path)
print(f'文档已生成: {output_path}')
