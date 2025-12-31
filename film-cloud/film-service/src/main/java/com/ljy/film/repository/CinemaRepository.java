package com.ljy.film.repository;

import com.ljy.film.domain.entity.SysCinema;
import com.ljy.film.mapper.CinemaMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 影院仓储（MySQL实现）
 */
@Repository
@RequiredArgsConstructor
public class CinemaRepository {

    private final CinemaMapper cinemaMapper;

    public Optional<SysCinema> findById(Long id) {
        SysCinema cinema = cinemaMapper.selectById(id);
        return Optional.ofNullable(cinema);
    }

    public List<SysCinema> findAll() {
        return cinemaMapper.selectAll();
    }

    public long count() {
        return cinemaMapper.selectAll().size();
    }
}
