package com.ljy.film.controller;

import com.ljy.film.common.PageResult;
import com.ljy.film.common.Result;
import com.ljy.film.domain.entity.SysMovie;
import com.ljy.film.service.MovieService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.*;

/**
 * 电影控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysMovie")
@RequiredArgsConstructor
public class MovieController {

    private final MovieService movieService;

    @Value("${server.port}")
    private String serverPort;

    /**
     * 分页查询电影列表
     */
    @GetMapping("/find")
    public Result<PageResult<SysMovie>> findByPage(
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {
        try {
            PageResult<SysMovie> result = movieService.findByPage(pageNum, pageSize);
            return Result.success(result);
        } catch (Exception e) {
            log.error("查询电影列表失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 根据ID查询电影详情
     */
    @GetMapping("/find/{movieId}")
    public Result<SysMovie> findById(@PathVariable Long movieId) {
        try {
            SysMovie movie = movieService.findById(movieId);
            return Result.success(movie);
        } catch (Exception e) {
            log.error("查询电影详情失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 创建电影（仅管理员）
     */
    @PostMapping
    public Result<SysMovie> create(
            @RequestBody SysMovie movie,
            @RequestHeader(value = "X-Auth-Roles", required = false) String currentRoles) {
        try {
            // 检查是否有管理员权限
            if (!"ROLE_ADMIN".equals(currentRoles)) {
                return Result.error("无权限创建电影，仅管理员可操作");
            }

            SysMovie createdMovie = movieService.create(movie);
            log.info("创建电影成功: {}, 服务端口: {}", createdMovie.getMovieName(), serverPort);
            return Result.success(createdMovie);
        } catch (Exception e) {
            log.error("创建电影失败", e);
            return Result.error(e.getMessage());
        }
    }
}
