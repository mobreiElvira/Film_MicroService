package com.ljy.user.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 用户实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysUser {

    private Long userId;

    private String userName;

    private String password;

    private String email;

    private String phoneNumber;

    private String role;  // ROLE_USER-普通用户 ROLE_ADMIN-管理员

    private Integer status;  // 0-禁用 1-启用

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
