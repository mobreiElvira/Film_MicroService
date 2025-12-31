package com.ljy.film.repository;

import com.ljy.film.domain.entity.SysMovie;
import com.ljy.film.mapper.MovieMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 电影仓储（MySQL实现）
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class MovieRepository {

    private final MovieMapper movieMapper;

    public SysMovie save(SysMovie movie) {
        if (movie.getMovieId() == null) {
            movieMapper.insert(movie);
            log.info("新增电影: movieId={}, movieName={}", movie.getMovieId(), movie.getMovieName());
        } else {
            movieMapper.update(movie);
            log.info("更新电影: movieId={}, movieName={}", movie.getMovieId(), movie.getMovieName());
        }
        return movie;
    }

    public Optional<SysMovie> findById(Long id) {
        SysMovie movie = movieMapper.selectById(id);
        return Optional.ofNullable(movie);
    }

    public List<SysMovie> findAll() {
        return movieMapper.selectAll();
    }

    public List<SysMovie> findByPage(int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return movieMapper.selectByPage(offset, pageSize);
    }

    public long count() {
        return movieMapper.count();
    }
}
