package com.ljy.film.controller;

import com.ljy.film.common.PageResult;
import com.ljy.film.common.Result;
import com.ljy.film.domain.entity.SysMovieCategory;
import com.ljy.film.service.MovieCategoryService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 电影分类控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysMovieCategory")
@RequiredArgsConstructor
public class MovieCategoryController {

    private final MovieCategoryService categoryService;

    /**
     * 查询所有电影分类
     */
    @GetMapping("/find")
    public Result<PageResult<SysMovieCategory>> findAll() {
        try {
            PageResult<SysMovieCategory> result = categoryService.findAll();
            return Result.success(result);
        } catch (Exception e) {
            log.error("查询电影分类失败", e);
            return Result.error(e.getMessage());
        }
    }
}
