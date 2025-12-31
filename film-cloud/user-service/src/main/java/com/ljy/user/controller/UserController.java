package com.ljy.user.controller;

import com.ljy.user.common.Result;
import com.ljy.user.domain.dto.LoginRequest;
import com.ljy.user.domain.dto.LoginResponse;
import com.ljy.user.domain.dto.RegisterRequest;
import com.ljy.user.domain.dto.UserDTO;
import com.ljy.user.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * 用户控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysUser")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @Value("${server.port}")
    private String serverPort;

    /**
     * 用户注册
     */
    @PostMapping("/register")
    public Result<UserDTO> register(@Validated @RequestBody RegisterRequest request) {
        try {
            UserDTO user = userService.register(request);
            log.info("用户注册成功: {}, 服务端口: {}", user.getUserName(), serverPort);
            return Result.success(user);
        } catch (Exception e) {
            log.error("用户注册失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 获取服务实例信息（用于负载均衡测试）
     */
    @GetMapping("/instance")
    public Result<String> getInstance() {
        String instanceInfo = "user-service running on port: " + serverPort;
        log.info("获取实例信息: {}", instanceInfo);
        return Result.success(instanceInfo);
    }

    /**
     * 用户登录
     */
    @PostMapping("/login")
    public Result<LoginResponse> login(@Validated @RequestBody LoginRequest request) {
        try {
            LoginResponse response = userService.login(request);
            return Result.success(response);
        } catch (Exception e) {
            log.error("用户登录失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 获取用户信息
     * 只有管理员可以查看所有用户信息，普通用户只能查看自己的信息
     */
    @GetMapping("/{userId}")
    public Result<UserDTO> getUserById(
            @PathVariable Long userId,
            @RequestHeader(value = "X-Auth-Username", required = false) String currentUsername,
            @RequestHeader(value = "X-Auth-Roles", required = false) String currentRoles) {
        try {
            // 检查是否有认证信息
            if (currentUsername == null || currentRoles == null) {
                return Result.error("未授权，请先登录");
            }

            // 获取当前用户信息
            UserDTO currentUser = userService.getUserByUsername(currentUsername);

            // 如果不是管理员，只能查看自己的信息
            if (!"ROLE_ADMIN".equals(currentRoles) && !userId.equals(currentUser.getUserId())) {
                return Result.error("无权限查看其他用户信息");
            }

            UserDTO user = userService.getUserById(userId);
            return Result.success(user);
        } catch (Exception e) {
            log.error("获取用户信息失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 健康检查
     */
    @GetMapping("/health")
    public Result<String> health() {
        return Result.success("User service is healthy");
    }
}
