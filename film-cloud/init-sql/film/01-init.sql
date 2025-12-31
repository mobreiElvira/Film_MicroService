-- 电影分类表
DROP TABLE IF EXISTS `sys_movie_category`;
CREATE TABLE `sys_movie_category` (
    `category_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    `category_name` VARCHAR(50) NOT NULL COMMENT '分类名称',
    `description` VARCHAR(200) COMMENT '分类描述',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`category_id`),
    UNIQUE KEY `uk_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影分类表';

-- 插入初始分类数据
INSERT INTO `sys_movie_category` (`category_id`, `category_name`, `description`, `create_time`) VALUES
(1, '动作', '动作电影', NOW()),
(2, '喜剧', '喜剧电影', NOW()),
(3, '科幻', '科幻电影', NOW()),
(4, '爱情', '爱情电影', NOW()),
(5, '动画', '动画电影', NOW());

-- 电影表
DROP TABLE IF EXISTS `sys_movie`;
CREATE TABLE `sys_movie` (
    `movie_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '电影ID',
    `movie_name` VARCHAR(100) NOT NULL COMMENT '电影名称',
    `director` VARCHAR(100) COMMENT '导演',
    `actors` VARCHAR(500) COMMENT '演员',
    `description` TEXT COMMENT '电影描述',
    `duration` INT COMMENT '时长（分钟）',
    `release_date` DATE COMMENT '上映日期',
    `poster` VARCHAR(500) COMMENT '海报URL',
    `rating` DECIMAL(3,1) COMMENT '评分',
    `category_id` BIGINT COMMENT '分类ID',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态(0-下架,1-上架)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`movie_id`),
    INDEX `idx_category` (`category_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影表';

-- 插入初始电影数据
INSERT INTO `sys_movie` (`movie_id`, `movie_name`, `director`, `actors`, `description`, `duration`, `release_date`, `poster`, `rating`, `category_id`, `status`, `create_time`, `update_time`) VALUES
(1, '流浪地球2', '郭帆', '吴京,刘德华', '这是一部精彩的电影', 120, '2023-01-22', 'http://example.com/poster1.jpg', 8.5, 3, 1, NOW(), NOW()),
(2, '满江红', '张艺谋', '沈腾,易烊千玺', '这是一部精彩的电影', 130, '2023-01-22', 'http://example.com/poster2.jpg', 8.6, 1, 1, NOW(), NOW()),
(3, '熊出没·伴我熊芯', '林汇达', '谭笑,张秉君', '这是一部精彩的电影', 140, '2023-01-22', 'http://example.com/poster3.jpg', 8.7, 5, 1, NOW(), NOW()),
(4, '无名', '程耳', '梁朝伟,王一博', '这是一部精彩的电影', 150, '2023-01-22', 'http://example.com/poster4.jpg', 8.8, 1, 1, NOW(), NOW()),
(5, '深海', '田晓鹏', '苏鑫,王亭文', '这是一部精彩的电影', 160, '2023-01-22', 'http://example.com/poster5.jpg', 8.9, 5, 1, NOW(), NOW());

-- 影院表
DROP TABLE IF EXISTS `sys_cinema`;
CREATE TABLE `sys_cinema` (
    `cinema_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '影院ID',
    `cinema_name` VARCHAR(100) NOT NULL COMMENT '影院名称',
    `address` VARCHAR(200) COMMENT '地址',
    `phone` VARCHAR(20) COMMENT '电话',
    `facilities` VARCHAR(500) COMMENT '设施描述',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态(0-停业,1-营业)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`cinema_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='影院表';

-- 插入初始影院数据
INSERT INTO `sys_cinema` (`cinema_id`, `cinema_name`, `address`, `phone`, `facilities`, `status`, `create_time`, `update_time`) VALUES
(1, '万达影城', '北京市朝阳区建国路1号', '010-12345678', 'IMAX,杜比全景声', 1, NOW(), NOW()),
(2, '星美国际影城', '上海市浦东新区世纪大道100号', '021-87654321', '4DX,杜比全景声', 1, NOW(), NOW());

-- 场次表
DROP TABLE IF EXISTS `sys_session`;
CREATE TABLE `sys_session` (
    `session_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '场次ID',
    `movie_id` BIGINT NOT NULL COMMENT '电影ID',
    `cinema_id` BIGINT NOT NULL COMMENT '影院ID',
    `hall_name` VARCHAR(50) COMMENT '影厅名称',
    `start_time` DATETIME NOT NULL COMMENT '开始时间',
    `end_time` DATETIME NOT NULL COMMENT '结束时间',
    `price` DECIMAL(10,2) NOT NULL COMMENT '票价',
    `total_seats` INT NOT NULL DEFAULT 100 COMMENT '总座位数',
    `available_seats` INT NOT NULL DEFAULT 100 COMMENT '可用座位数',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态(0-已结束,1-可预订,2-已满座)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`session_id`),
    INDEX `idx_movie` (`movie_id`),
    INDEX `idx_cinema` (`cinema_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='场次表';

-- 插入初始场次数据
INSERT INTO `sys_session` (`session_id`, `movie_id`, `cinema_id`, `hall_name`, `start_time`, `end_time`, `price`, `total_seats`, `available_seats`, `status`, `create_time`, `update_time`) VALUES
(1, 1, 1, '1号厅', '2025-12-28 10:00:00', '2025-12-28 12:00:00', 45.00, 100, 100, 1, NOW(), NOW()),
(2, 1, 1, '2号厅', '2025-12-28 14:00:00', '2025-12-28 16:00:00', 50.00, 100, 100, 1, NOW(), NOW()),
(3, 2, 2, '1号厅', '2025-12-28 10:30:00', '2025-12-28 12:40:00', 55.00, 100, 100, 1, NOW(), NOW());
