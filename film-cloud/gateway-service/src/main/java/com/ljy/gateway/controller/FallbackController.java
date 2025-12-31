package com.ljy.gateway.controller;

import com.alibaba.fastjson.JSON;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import reactor.core.publisher.Mono;

import java.util.HashMap;
import java.util.Map;

/**
 * 降级处理控制器
 * 当服务熔断时，返回友好的错误信息
 */
@Slf4j
@RestController
@RequestMapping("/fallback")
public class FallbackController {

    /**
     * 用户服务降级
     */
    @GetMapping("/user")
    public Mono<Map<String, Object>> userFallback() {
        log.warn("用户服务熔断降级");
        Map<String, Object> result = new HashMap<>();
        result.put("code", 503);
        result.put("msg", "用户服务暂时不可用，请稍后再试");
        result.put("data", null);
        return Mono.just(result);
    }

    /**
     * 电影服务降级
     */
    @GetMapping("/film")
    public Mono<Map<String, Object>> filmFallback() {
        log.warn("电影服务熔断降级");
        Map<String, Object> result = new HashMap<>();
        result.put("code", 503);
        result.put("msg", "电影服务暂时不可用，请稍后再试");
        result.put("data", null);
        return Mono.just(result);
    }

    /**
     * 票务服务降级
     */
    @GetMapping("/ticket")
    public Mono<Map<String, Object>> ticketFallback() {
        log.warn("票务服务熔断降级");
        Map<String, Object> result = new HashMap<>();
        result.put("code", 503);
        result.put("msg", "票务服务暂时不可用，请稍后再试");
        result.put("data", null);
        return Mono.just(result);
    }

    /**
     * 通用降级处理
     */
    @GetMapping("/{service}")
    public Mono<Map<String, Object>> defaultFallback(@PathVariable String service) {
        log.warn("服务 {} 熔断降级", service);
        Map<String, Object> result = new HashMap<>();
        result.put("code", 503);
        result.put("msg", service + " 服务暂时不可用，请稍后再试");
        result.put("data", null);
        return Mono.just(result);
    }
}
