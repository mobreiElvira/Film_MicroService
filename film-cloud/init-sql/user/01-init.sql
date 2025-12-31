-- 用户表初始化脚本
DROP TABLE IF EXISTS `sys_user`;

CREATE TABLE `sys_user` (
    `user_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `user_name` VARCHAR(50) NOT NULL COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
    `email` VARCHAR(100) NOT NULL COMMENT '邮箱',
    `phone_number` VARCHAR(20) NOT NULL COMMENT '手机号',
    `role` VARCHAR(50) NOT NULL DEFAULT 'ROLE_USER' COMMENT '角色(ROLE_USER/ROLE_ADMIN)',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态(0-禁用,1-启用)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`user_id`),
    UNIQUE KEY `uk_user_name` (`user_name`),
    UNIQUE KEY `uk_email` (`email`),
    INDEX `idx_phone` (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统用户表';

-- 插入管理员账号
-- 密码: admin123 (BCrypt加密后)
INSERT INTO `sys_user` (`user_id`, `user_name`, `password`, `email`, `phone_number`, `role`, `status`, `create_time`, `update_time`)
VALUES (1, 'admin', '$2a$10$P0XMOzo9raq37CYylqJVKuEAMMz4/CQMhYj0ryjLi6nNvUIR0iAN.', 'admin@test.com', '13800138000', 'ROLE_ADMIN', 1, NOW(), NOW());
