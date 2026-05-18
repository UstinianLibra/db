from flask import Flask, request, jsonify, send_from_directory
import pymysql
import os

app = Flask(__name__, static_folder='static')

# ── 数据库连接配置 ──────────────────────────────────────────
DB_CONFIG = {
    'host':        '127.0.0.1', 
    'port':        3306, 
    'user':        'root',
    'password':    '202401sql',
    'db':          'movie_database',
    'charset':     'utf8mb4',
    'cursorclass': pymysql.cursors.DictCursor 
}

def get_db():
    return pymysql.connect(**DB_CONFIG)

# ── 静态页面
@app.route('/')
def index():
    return send_from_directory('static', 'index.html')

# 一、影视作品列表
@app.route('/api/works', methods=['GET'])
def get_works():
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM 影视作品 ORDER BY 年份 DESC")
            return jsonify(cur.fetchall())
    finally:
        conn.close()

# 二、含事务的删除操作
@app.route('/api/works/<film_name>', methods=['DELETE'])
def delete_work(film_name):
    conn = get_db()
    try:
        conn.begin()
        with conn.cursor() as cur:
            cur.execute('DELETE FROM 评分   WHERE 片名_影视作品=%s', (film_name,))
            cur.execute('DELETE FROM 观看   WHERE 片名_影视作品=%s', (film_name,))
            cur.execute('DELETE FROM 参演   WHERE 片名_影视作品=%s', (film_name,))
            cur.execute('DELETE FROM 合作   WHERE 片名=%s',          (film_name,))
            cur.execute('DELETE FROM 电影   WHERE 片名=%s',          (film_name,))
            cur.execute('DELETE FROM 电视剧 WHERE 片名=%s',          (film_name,))
            cur.execute('DELETE FROM 奖项   WHERE 片名=%s',          (film_name,))
            cur.execute('DELETE FROM 影视作品 WHERE 片名=%s',        (film_name,))
        conn.commit()
        return jsonify({'success': True, 'message': f'《{film_name}》及所有关联记录已删除'})
    except Exception as e:
        conn.rollback()
        return jsonify({'success': False, 'message': str(e)}), 500
    finally:
        conn.close()

# 三、触发器控制下的添加参演
@app.route('/api/cast', methods=['POST'])
def add_cast():
    data = request.json
    actor = data.get('actor')
    film  = data.get('film')
    role  = data.get('role')
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute(
                'INSERT INTO 参演(名字_演员, 片名_影视作品, 角色) VALUES(%s,%s,%s)',
                (actor, film, role)
            )
        conn.commit()
        return jsonify({'success': True, 'message': f'添加成功，已自动更新{actor}的作品数'})
    except pymysql.err.IntegrityError as e:
        return jsonify({'success': False, 'message': '该参演记录已存在'}), 400
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500
    finally:
        conn.close()

@app.route('/api/actors', methods=['GET'])
def get_actors():
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM 演员")
            return jsonify(cur.fetchall())
    finally:
        conn.close()

# 四、存储过程控制下的评分更新
@app.route('/api/score', methods=['POST'])
def update_score():
    data     = request.json
    user_id  = data.get('user_id')
    film     = data.get('film')
    score    = data.get('score')
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.callproc('sp_update_score', (user_id, film, score))
        conn.commit()
        return jsonify({'success': True, 'message': '评分成功'})
    except pymysql.err.OperationalError as e:
        return jsonify({'success': False, 'message': e.args[1]}), 400
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500
    finally:
        conn.close()

@app.route('/api/users', methods=['GET'])
def get_users():
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT 账号 FROM 用户")
            return jsonify(cur.fetchall())
    finally:
        conn.close()

# 五、视图查询演员作品
@app.route('/api/actor_works', methods=['GET'])
def get_actor_works():
    actor_name = request.args.get('name', '')
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute(
                'SELECT * FROM v_actor_works WHERE 演员姓名=%s ORDER BY 年份 DESC',
                (actor_name,)
            )
            return jsonify(cur.fetchall())
    finally:
        conn.close()

if __name__ == '__main__':
    app.run(debug=True)
