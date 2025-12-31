package com.ljy.film.service;

import com.ljy.film.domain.entity.SysCinema;
import com.ljy.film.repository.CinemaRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 影院服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CinemaService {

    private final CinemaRepository cinemaRepository;

    /**
     * 查询所有影院
     */
    public List<SysCinema> findAll() {
        return cinemaRepository.findAll();
    }

    /**
     * 根据ID查询影院
     */
    public SysCinema findById(Long cinemaId) {
        return cinemaRepository.findById(cinemaId)
                .orElseThrow(() -> new RuntimeException("影院不存在"));
    }
}
