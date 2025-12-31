package com.ljy.film.repository;

import com.ljy.film.domain.entity.SysMovieCategory;
import com.ljy.film.mapper.MovieCategoryMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 电影分类仓储（MySQL实现）
 */
@Repository
@RequiredArgsConstructor
public class MovieCategoryRepository {

    private final MovieCategoryMapper movieCategoryMapper;

    public Optional<SysMovieCategory> findById(Long id) {
        SysMovieCategory category = movieCategoryMapper.selectById(id);
        return Optional.ofNullable(category);
    }

    public List<SysMovieCategory> findAll() {
        return movieCategoryMapper.selectAll();
    }
}
