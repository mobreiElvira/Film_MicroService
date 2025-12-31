-- 订单表
DROP TABLE IF EXISTS `sys_bill`;
CREATE TABLE `sys_bill` (
    `bill_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '订单ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `session_id` BIGINT NOT NULL COMMENT '场次ID',
    `seats` VARCHAR(500) NOT NULL COMMENT '座位信息，格式：1-5,1-6',
    `total_price` DECIMAL(10,2) NOT NULL COMMENT '总价',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态(0-已取消,1-待支付,2-已支付,3-已完成)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`bill_id`),
    INDEX `idx_user` (`user_id`),
    INDEX `idx_session` (`session_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';
