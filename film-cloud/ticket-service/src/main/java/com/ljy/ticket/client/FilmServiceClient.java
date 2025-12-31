package com.ljy.ticket.client;

import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;

import java.util.Map;

/**
 * 电影服务 Feign 客户端
 * ticket-service 通过此接口调用 film-service
 */
@FeignClient(name = "film-service")
public interface FilmServiceClient {

    /**
     * 根据场次ID查询场次信息
     * @param sessionId 场次ID
     * @return 场次信息
     */
    @GetMapping("/sysSession/{sessionId}")
    @CircuitBreaker(name = "filmService", fallbackMethod = "getSessionFallback")
    Map<String, Object> getSessionById(@PathVariable("sessionId") Integer sessionId);

    /**
     * 更新座位状态
     * @param sessionId 场次ID
     * @param seats 座位信息
     * @return 更新结果
     */
    @PutMapping("/sysSession/updateSeats")
    @CircuitBreaker(name = "filmService", fallbackMethod = "updateSeatsFallback")
    Map<String, Object> updateSeats(@RequestBody Map<String, Object> seats);

    /**
     * 根据电影ID查询电影信息
     * @param movieId 电影ID
     * @return 电影信息
     */
    @GetMapping("/sysMovie/{movieId}")
    @CircuitBreaker(name = "filmService", fallbackMethod = "getMovieFallback")
    Map<String, Object> getMovieById(@PathVariable("movieId") Integer movieId);

    /**
     * 更新电影票房
     * @param movieId 电影ID
     * @param boxOffice 票房金额
     * @return 更新结果
     */
    @PutMapping("/sysMovie/updateBoxOffice")
    @CircuitBreaker(name = "filmService", fallbackMethod = "updateBoxOfficeFallback")
    Map<String, Object> updateBoxOffice(@RequestBody Map<String, Object> params);

    // ========== Fallback 降级方法 ==========

    default Map<String, Object> getSessionFallback(Integer sessionId, Exception ex) {
        return Map.of("code", 500, "msg", "电影服务暂时不可用，请稍后再试");
    }

    default Map<String, Object> updateSeatsFallback(Map<String, Object> seats, Exception ex) {
        return Map.of("code", 500, "msg", "座位更新失败，请稍后再试");
    }

    default Map<String, Object> getMovieFallback(Integer movieId, Exception ex) {
        return Map.of("code", 500, "msg", "电影信息查询失败");
    }

    default Map<String, Object> updateBoxOfficeFallback(Map<String, Object> params, Exception ex) {
        return Map.of("code", 500, "msg", "票房更新失败");
    }
}
