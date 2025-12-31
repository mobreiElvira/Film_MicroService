package com.ljy.film.client;

import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import java.util.Map;

/**
 * 用户服务 Feign 客户端
 * film-service 通过此接口调用 user-service
 */
@FeignClient(name = "user-service", path = "/sysUser")
public interface UserServiceClient {

    /**
     * 根据用户ID查询用户信息
     * @param userId 用户ID
     * @return 用户信息
     */
    @GetMapping("/{userId}")
    Map<String, Object> getUserById(@PathVariable("userId") Integer userId);

    /**
     * 验证用户token是否有效
     * @param token JWT token
     * @return 验证结果
     */
    @GetMapping("/validate")
    Map<String, Object> validateToken(@PathVariable("token") String token);
}
