package com.ljy.gateway.filter;

import com.ljy.gateway.security.JwtTokenProvider;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.util.AntPathMatcher;
import org.springframework.util.StringUtils;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.nio.charset.StandardCharsets;
import java.util.List;

/**
 * JWT 认证过滤器
 * 验证请求中的 JWT Token
 */
@Slf4j
@Component
public class AuthFilter implements GlobalFilter, Ordered {

    @Autowired
    private JwtTokenProvider jwtTokenProvider;

    @Value("${auth.whitelist}")
    private List<String> whiteList;

    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        String path = request.getPath().value();

        log.debug("认证过滤器处理请求: {}", path);

        // 检查是否在白名单中
        if (isWhiteList(path)) {
            log.debug("路径 {} 在白名单中，直接放行", path);
            return chain.filter(exchange);
        }

        // 获取 Authorization 头
        String authHeader = request.getHeaders().getFirst("Authorization");

        // 检查是否携带 Token
        if (!StringUtils.hasText(authHeader)) {
            log.warn("请求路径: {} 缺少 Authorization header", path);
            return unauthorized(exchange, "未授权，请先登录");
        }

        // 检查 Token 格式 (Bearer xxx)
        if (!authHeader.startsWith("Bearer ")) {
            log.warn("请求路径: {} 的 Authorization header 格式错误", path);
            return unauthorized(exchange, "Token 格式错误");
        }

        // 提取 Token
        String token = authHeader.substring(7);

        // 验证 Token
        if (!jwtTokenProvider.validateToken(token)) {
            log.warn("请求路径: {} 的 Token 验证失败", path);
            return unauthorized(exchange, "Token 无效或已过期，请重新登录");
        }

        // Token 验证成功，提取用户信息并添加到请求头
        try {
            String username = jwtTokenProvider.getUsernameFromToken(token);
            String roles = jwtTokenProvider.getRolesFromToken(token);

            // 将用户信息添加到请求头，传递给下游服务
            ServerHttpRequest mutatedRequest = request.mutate()
                    .header("X-Auth-Username", username)
                    .header("X-Auth-Roles", roles)
                    .build();

            ServerWebExchange mutatedExchange = exchange.mutate()
                    .request(mutatedRequest)
                    .build();

            log.debug("Token 验证成功，用户: {}, 角色: {}", username, roles);

            // 检查 Token 是否即将过期
            if (jwtTokenProvider.isTokenExpiringSoon(token)) {
                log.info("用户 {} 的 Token 即将过期，建议刷新", username);
                // 可以添加响应头提示前端刷新 Token
                exchange.getResponse().getHeaders().add("X-Token-Refresh-Hint", "true");
            }

            return chain.filter(mutatedExchange);

        } catch (Exception e) {
            log.error("解析 Token 失败: {}", e.getMessage());
            return unauthorized(exchange, "Token 解析失败");
        }
    }

    /**
     * 检查路径是否在白名单中
     * 支持 Ant 风格的路径匹配（例如 /actuator/**）
     */
    private boolean isWhiteList(String path) {
        for (String pattern : whiteList) {
            if (pathMatcher.match(pattern, path)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 返回未授权响应
     */
    private Mono<Void> unauthorized(ServerWebExchange exchange, String message) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(HttpStatus.UNAUTHORIZED);
        response.getHeaders().add("Content-Type", "application/json;charset=UTF-8");

        String body = String.format("{\"code\":401,\"msg\":\"%s\"}", message);

        return response.writeWith(
            Mono.just(response.bufferFactory().wrap(body.getBytes(StandardCharsets.UTF_8)))
        );
    }

    @Override
    public int getOrder() {
        return -50; // 在日志过滤器之后，但在路由之前执行
    }
}
