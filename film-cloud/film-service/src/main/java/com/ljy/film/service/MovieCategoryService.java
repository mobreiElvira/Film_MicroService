package com.ljy.film.service;

import com.ljy.film.common.PageResult;
import com.ljy.film.domain.entity.SysMovieCategory;
import com.ljy.film.repository.MovieCategoryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 电影分类服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MovieCategoryService {

    private final MovieCategoryRepository categoryRepository;

    /**
     * 查询所有分类
     */
    public PageResult<SysMovieCategory> findAll() {
        List<SysMovieCategory> list = categoryRepository.findAll();
        return new PageResult<>((long) list.size(), list);
    }
}
