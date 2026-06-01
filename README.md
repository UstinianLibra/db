# 影视作品数据管理系统

基于 Flask + MySQL 的 B/S 架构数据库工程作业演示系统。

## 功能模块

| 页面 | 功能 | 对应数据库特性 |
|------|------|--------------|
| 影视作品列表 | 浏览全部作品，支持删除 | 事务（Transaction） |
| 添加参演 | 录入演员参演记录 | 触发器（Trigger） |
| 用户评分 | 用户对已观看作品评分 | 存储过程（Stored Procedure） |
| 演员查询 | 按姓名查询演员参演作品 | 视图（View） |

## 技术栈

- **后台**：Python 3 + Flask
- **数据库**：MySQL 8.0
- **前端**：HTML / CSS / JavaScript

## 目录结构

```
movie_system/
├── app.py              # Flask 后台，提供 API 接口
├── static/
│   └── index.html      # 前端页面
└── venv/               # Python 虚拟环境
data.sql                # 测试数据
movie_database_complete.sql  # 建表、触发器、存储过程、视图
```

## 运行方法

### 前提条件

- 已安装 Python 3
- 已安装 MySQL，并导入 `movie_database_complete.sql` 和 `data.sql`

### 第一步：进入项目目录

```bash
cd movie_system
```

### 第二步：激活虚拟环境

```bash
source venv/bin/activate
```

### 第三步：安装依赖（首次运行需要）

```bash
python3 -m pip install flask pymysql
```

> 如遇 SSL 证书错误，改用：
> ```bash
> python3 -m pip install --trusted-host pypi.org --trusted-host files.pythonhosted.org flask pymysql
> ```

### 第四步：修改数据库配置

打开 `app.py`，将第 10 行的密码改为你的 MySQL 密码：

```python
'password': 'your_password',
```

### 第五步：启动服务

```bash
python3 app.py
```

### 第六步：访问系统

打开浏览器，访问：

```
http://127.0.0.1:5000
```

## 数据库说明

数据库名：`movie_database`，共 13 张表，包含：

- 触发器：`trg_cast_insert` / `trg_cast_delete`（自动维护演员作品数）
- 存储过程：`sp_update_score`（带校验的评分写入）
- 视图：`v_actor_works`（聚合演员参演信息）
