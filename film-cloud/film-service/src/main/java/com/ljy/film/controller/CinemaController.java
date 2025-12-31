package com.ljy.film.controller;

import com.ljy.film.common.Result;
import com.ljy.film.domain.entity.SysCinema;
import com.ljy.film.service.CinemaService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 影院控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysCinema")
@RequiredArgsConstructor
public class CinemaController {

    private final CinemaService cinemaService;

    /**
     * 查询影院（返回第一个影院，模拟分页查询）
     */
    @GetMapping
    public Result<SysCinema> findCinema(
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {
        try {
            List<SysCinema> cinemas = cinemaService.findAll();
            if (!cinemas.isEmpty()) {
                return Result.success(cinemas.get(0));
            }
            return Result.error("没有找到影院");
        } catch (Exception e) {
            log.error("查询影院失败", e);
            return Result.error(e.getMessage());
        }
    }
}
