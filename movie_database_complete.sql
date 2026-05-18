-- 影视作品数据管理系统

DROP DATABASE IF EXISTS movie_database;
CREATE DATABASE movie_database
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;  -- 显式指定字符集，支持中文/emoji
USE movie_database;
-- 1. 制片公司
CREATE TABLE 制片公司 (
    编号       INT            PRIMARY KEY AUTO_INCREMENT,
    名称       VARCHAR(100)   NOT NULL UNIQUE,           -- 公司名称加唯一约束
    创立日期   DATE,
    地区       VARCHAR(50)
) ENGINE=InnoDB COMMENT='制片公司基本信息';

-- 2. 导演
CREATE TABLE 导演 (
    名字       VARCHAR(50)    PRIMARY KEY,
    性别       CHAR(1)        CHECK (性别 IN ('男','女')), 
    作品数     INT            NOT NULL DEFAULT 0 CHECK (作品数 >= 0)
) ENGINE=InnoDB COMMENT='导演基本信息';
-- 3. 演员
CREATE TABLE 演员 (
    名字       VARCHAR(50)    PRIMARY KEY,
    性别       CHAR(1)        CHECK (性别 IN ('男','女')),
    国籍       VARCHAR(50),
    作品数     INT            NOT NULL DEFAULT 0 CHECK (作品数 >= 0),
    出道日期   DATE
) ENGINE=InnoDB COMMENT='演员基本信息';

-- 4. 影视作品
CREATE TABLE 影视作品 (
    片名           VARCHAR(100)       PRIMARY KEY,
    年份           YEAR,                                    
    类型           ENUM('电影','电视剧','综艺','纪录片','其他'), 
    地区           VARCHAR(50),
    名字_导演      VARCHAR(50)        NOT NULL,
    编号_制片公司  INT                NOT NULL,
    资金           DECIMAL(15, 2),                         
    FOREIGN KEY (名字_导演)     REFERENCES 导演(名字)     ON UPDATE CASCADE,
    FOREIGN KEY (编号_制片公司) REFERENCES 制片公司(编号) ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='影视作品主表';

-- 5. 电视剧
CREATE TABLE 电视剧 (
    片名       VARCHAR(100)   PRIMARY KEY,
    集数       SMALLINT       NOT NULL CHECK (集数 > 0),   -- [优化] 添加合理约束
    FOREIGN KEY (片名) REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='电视剧扩展属性';

-- 6. 电影
CREATE TABLE 电影 (
    片名       VARCHAR(100)   PRIMARY KEY,
    时长       SMALLINT       NOT NULL CHECK (时长 > 0),   -- [优化] 原版 CHARACTERS 错误，改为 SMALLINT（分钟）
    FOREIGN KEY (片名) REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='电影扩展属性（时长单位：分钟）';

-- 7. 奖项
CREATE TABLE 奖项 (
    名称       VARCHAR(100)   PRIMARY KEY,
    创立年份   YEAR,
    颁发机构   VARCHAR(100),
    获奖日期   DATE,
    片名       VARCHAR(100),                               -- [优化] 增加 片名 外键，体现"一种奖项只颁发给一部作品"
    FOREIGN KEY (片名) REFERENCES 影视作品(片名) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='奖项信息，每种奖项最多颁给一部作品';

-- 8. 用户
CREATE TABLE 用户 (
    账号       VARCHAR(50)    PRIMARY KEY,
    注册日期   DATE           NOT NULL DEFAULT (CURRENT_DATE),  -- [优化] 默认当天
    观影数     INT            NOT NULL DEFAULT 0 CHECK (观影数 >= 0)
) ENGINE=InnoDB COMMENT='用户账号信息';

-- 9. 关系表
CREATE TABLE 参演 (
    名字_演员      VARCHAR(50)    NOT NULL,
    片名_影视作品  VARCHAR(100)   NOT NULL,
    角色           VARCHAR(100),
    PRIMARY KEY (名字_演员, 片名_影视作品),
    FOREIGN KEY (名字_演员)    REFERENCES 演员(名字)     ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (片名_影视作品) REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='演员参演关系';

CREATE TABLE 关注 (
    账号_用户  VARCHAR(50)    NOT NULL,
    名字_演员  VARCHAR(50)    NOT NULL,
    关注日期   DATE           DEFAULT (CURRENT_DATE),           -- [优化] 记录关注时间
    PRIMARY KEY (账号_用户, 名字_演员),
    FOREIGN KEY (账号_用户) REFERENCES 用户(账号)  ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (名字_演员) REFERENCES 演员(名字)  ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='用户关注演员';

CREATE TABLE 合作 (
    演员名字   VARCHAR(50)    NOT NULL,
    导演名字   VARCHAR(50)    NOT NULL,
    片名       VARCHAR(100)   NOT NULL,
    PRIMARY KEY (演员名字, 导演名字, 片名),
    FOREIGN KEY (演员名字) REFERENCES 演员(名字)     ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (导演名字) REFERENCES 导演(名字)     ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (片名)     REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='演员与导演的合作关系';

CREATE TABLE 观看 (
    账号_用户      VARCHAR(50)    NOT NULL,
    片名_影视作品  VARCHAR(100)   NOT NULL,
    观看日期       DATE           DEFAULT (CURRENT_DATE),
    PRIMARY KEY (账号_用户, 片名_影视作品),
    FOREIGN KEY (账号_用户)    REFERENCES 用户(账号)     ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (片名_影视作品) REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='用户观看记录';

CREATE TABLE 评分 (
    账号_用户      VARCHAR(50)    NOT NULL,
    片名_影视作品  VARCHAR(100)   NOT NULL,
    分数           DECIMAL(3,1)   NOT NULL CHECK (分数 BETWEEN 0 AND 10), -- [优化] DECIMAL + CHECK
    评分日期       DATE           DEFAULT (CURRENT_DATE),
    PRIMARY KEY (账号_用户, 片名_影视作品),
    FOREIGN KEY (账号_用户)    REFERENCES 用户(账号)     ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (片名_影视作品) REFERENCES 影视作品(片名) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='用户评分记录（0~10分，精度0.1）';

-- 索引（[优化] 为高频查询字段添加索引）
CREATE INDEX idx_影视作品_类型  ON 影视作品(类型);
CREATE INDEX idx_影视作品_年份  ON 影视作品(年份);
CREATE INDEX idx_影视作品_地区  ON 影视作品(地区);
CREATE INDEX idx_参演_片名      ON 参演(片名_影视作品);
CREATE INDEX idx_评分_片名      ON 评分(片名_影视作品);
CREATE INDEX idx_观看_片名      ON 观看(片名_影视作品);

-- 触发器（[优化] 新增，自动维护冗余计数字段）

-- 5-1. 参演 INSERT
DELIMITER $$
CREATE TRIGGER trg_cast_insert
AFTER INSERT ON 参演
FOR EACH ROW
BEGIN
    UPDATE 演员 SET 作品数 = 作品数 + 1 WHERE 名字 = NEW.名字_演员;
END$$

-- 5-2. 参演 DELETE 
CREATE TRIGGER trg_cast_delete
AFTER DELETE ON 参演
FOR EACH ROW
BEGIN
    UPDATE 演员 SET 作品数 = GREATEST(作品数 - 1, 0) WHERE 名字 = OLD.名字_演员;
END$$

-- 5-3. 观看 INSERT
CREATE TRIGGER trg_watch_insert
AFTER INSERT ON 观看
FOR EACH ROW
BEGIN
    UPDATE 用户 SET 观影数 = 观影数 + 1 WHERE 账号 = NEW.账号_用户;
END$$

-- 5-4. 观看 DELETE
CREATE TRIGGER trg_watch_delete
AFTER DELETE ON 观看
FOR EACH ROW
BEGIN
    UPDATE 用户 SET 观影数 = GREATEST(观影数 - 1, 0) WHERE 账号 = OLD.账号_用户;
END$$

-- 5-5. 影视作品 INSERT
CREATE TRIGGER trg_work_insert
AFTER INSERT ON 影视作品
FOR EACH ROW
BEGIN
    UPDATE 导演 SET 作品数 = 作品数 + 1 WHERE 名字 = NEW.名字_导演;
END$$

-- 5-6. 影视作品 DELETE 
CREATE TRIGGER trg_work_delete
AFTER DELETE ON 影视作品
FOR EACH ROW
BEGIN
    UPDATE 导演 SET 作品数 = GREATEST(作品数 - 1, 0) WHERE 名字 = OLD.名字_导演;
END$$
DELIMITER ;

-- 存储过程（[优化] 新增，带校验的评分 UPSERT）
DELIMITER $$
CREATE PROCEDURE sp_update_score(
    IN  p_account   VARCHAR(50),
    IN  p_film      VARCHAR(100),
    IN  p_score     DECIMAL(3,1)
)
BEGIN
    -- 校验分数范围
    IF p_score < 0 OR p_score > 10 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = '评分必须在0~10之间';
    END IF;
    -- 校验用户是否已观看该作品
    IF NOT EXISTS (
        SELECT 1 FROM 观看
        WHERE 账号_用户 = p_account AND 片名_影视作品 = p_film
    ) THEN
        SIGNAL SQLSTATE '45001'
            SET MESSAGE_TEXT = '用户尚未观看该作品，无法评分';
    END IF;
    -- 有则更新，无则插入
    INSERT INTO 评分(账号_用户, 片名_影视作品, 分数, 评分日期)
        VALUES(p_account, p_film, p_score, CURDATE())
    ON DUPLICATE KEY UPDATE
        分数     = p_score,
        评分日期 = CURDATE();
END$$
DELIMITER ;

-- 视图（[优化] 新增，聚合演员作品信息）
CREATE OR REPLACE VIEW v_actor_works AS
SELECT
    a.名字        AS 演员姓名,
    a.性别,
    a.国籍,
    a.作品数,
    p.片名_影视作品 AS 作品名称,
    p.角色,
    w.年份,
    w.类型,
    w.地区
FROM 演员 a
LEFT JOIN 参演 p ON a.名字 = p.名字_演员
LEFT JOIN 影视作品 w ON p.片名_影视作品 = w.片名;

-- 查询示例

-- ① 单表查询：查询所有中国男演员，按作品数降序
SELECT 名字, 性别, 国籍, 作品数
FROM 演员
WHERE 国籍 = '中国' AND 性别 = '男'
ORDER BY 作品数 DESC;

-- ② 多表连接查询：演员及其参演的影视作品
SELECT
    a.名字  AS 演员姓名,
    a.性别,
    a.国籍,
    s.片名_影视作品 AS 作品名称,
    s.角色
FROM 演员 a
LEFT JOIN 参演 s ON a.名字 = s.名字_演员
ORDER BY a.作品数 DESC;

-- ③ 嵌套查询：查询用户评分高于该作品平均分的记录
SELECT
    s.账号_用户,
    s.片名_影视作品,
    s.分数,
    s.评分日期
FROM 评分 s
WHERE s.分数 > (
    SELECT AVG(分数)
    FROM 评分 s2
    WHERE s2.片名_影视作品 = s.片名_影视作品
);

-- ④ EXISTS 查询：查询至少被一个用户关注的演员及关注人数
SELECT
    a.名字,
    a.国籍,
    a.作品数,
    COUNT(f.账号_用户) AS 关注人数
FROM 演员 a
JOIN 关注 f ON f.名字_演员 = a.名字
GROUP BY a.名字, a.国籍, a.作品数
ORDER BY 关注人数 DESC;

-- ⑤ 聚合查询：统计不同类型影视作品数量
SELECT
    类型,
    COUNT(*)      AS 作品数量,
    AVG(资金)     AS 平均投资,
    MIN(年份)     AS 最早年份,
    MAX(年份)     AS 最晚年份
FROM 影视作品
GROUP BY 类型
ORDER BY 作品数量 DESC;

-- ⑥ 视图查询：查询某演员所有作品
SELECT 演员姓名, 作品名称, 角色, 年份, 类型
FROM v_actor_works
WHERE 演员姓名 = '张三'
ORDER BY 年份 DESC;

-- ⑦ 含事务的删除
START TRANSACTION;
    DELETE FROM 评分   WHERE 片名_影视作品 = '示例电影';
    DELETE FROM 观看   WHERE 片名_影视作品 = '示例电影';
    DELETE FROM 参演   WHERE 片名_影视作品 = '示例电影';
    DELETE FROM 合作   WHERE 片名           = '示例电影';
    DELETE FROM 奖项   WHERE 片名           = '示例电影';
    DELETE FROM 电影   WHERE 片名           = '示例电影';
    DELETE FROM 电视剧 WHERE 片名           = '示例电影';
    DELETE FROM 影视作品 WHERE 片名         = '示例电影';
COMMIT;
SELECT * FROM 参演 WHERE 名字_演员 = '摩根·弗里曼' AND 片名_影视作品 = '肖申克的救赎';
DESC 参演;
SELECT TABLE_SCHEMA FROM information_schema.TABLES WHERE TABLE_NAME = '参演';
SELECT TABLE_SCHEMA FROM information_schema.TABLES WHERE TABLE_NAME = '影视作品';
INSERT INTO 影视作品(片名, 年份, 类型, 地区) VALUES ('肖申克的救赎', 1994, '电影', '美国');