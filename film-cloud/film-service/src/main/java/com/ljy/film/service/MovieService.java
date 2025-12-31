package com.ljy.film.service;

import com.ljy.film.common.PageResult;
import com.ljy.film.domain.entity.SysMovie;
import com.ljy.film.repository.MovieRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 电影服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MovieService {

    private final MovieRepository movieRepository;

    /**
     * 分页查询电影
     */
    public PageResult<SysMovie> findByPage(int pageNum, int pageSize) {
        long total = movieRepository.count();
        List<SysMovie> list = movieRepository.findByPage(pageNum, pageSize);
        return new PageResult<>(total, list);
    }

    /**
     * 根据ID查询电影
     */
    public SysMovie findById(Long movieId) {
        return movieRepository.findById(movieId)
                .orElseThrow(() -> new RuntimeException("电影不存在"));
    }

    /**
     * 创建电影
     */
    public SysMovie create(SysMovie movie) {
        return movieRepository.save(movie);
    }
}
