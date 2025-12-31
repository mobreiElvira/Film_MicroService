package com.ljy.ticket.client;

import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Map;

/**
 * 用户服务 Feign 客户端
 * ticket-service 通过此接口调用 user-service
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
}
