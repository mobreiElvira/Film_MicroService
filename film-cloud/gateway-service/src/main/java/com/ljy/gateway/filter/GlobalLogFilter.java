package com.ljy.gateway.filter;

import lombok.extern.slf4j.Slf4j;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 全局日志过滤器
 * 记录所有请求的日志信息
 */
@Slf4j
@Component
public class GlobalLogFilter implements GlobalFilter, Ordered {

    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();

        // 记录请求信息
        String requestPath = request.getPath().pathWithinApplication().value();
        String requestMethod = request.getMethodValue();
        String clientIp = request.getRemoteAddress() != null
            ? request.getRemoteAddress().getAddress().getHostAddress()
            : "unknown";

        log.info("========== Gateway Request ==========");
        log.info("请求时间: {}", LocalDateTime.now().format(FORMATTER));
        log.info("请求路径: {} {}", requestMethod, requestPath);
        log.info("客户端IP: {}", clientIp);
        log.info("请求参数: {}", request.getQueryParams());
        log.info("====================================");

        long startTime = System.currentTimeMillis();

        return chain.filter(exchange).then(Mono.fromRunnable(() -> {
            long endTime = System.currentTimeMillis();
            long duration = endTime - startTime;

            log.info("========== Gateway Response ==========");
            log.info("响应状态: {}", exchange.getResponse().getStatusCode());
            log.info("处理耗时: {} ms", duration);
            log.info("=====================================");
        }));
    }

    @Override
    public int getOrder() {
        return -100; // 优先级最高
    }
}
