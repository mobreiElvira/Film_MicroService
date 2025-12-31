package com.ljy.film.repository;

import com.ljy.film.domain.entity.SysSession;
import com.ljy.film.mapper.SessionMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 场次仓储（MySQL实现）
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class SessionRepository {

    private final SessionMapper sessionMapper;

    public SysSession save(SysSession session) {
        if (session.getSessionId() == null) {
            sessionMapper.insert(session);
            log.info("新增场次: sessionId={}, movieId={}", session.getSessionId(), session.getMovieId());
        } else {
            sessionMapper.update(session);
            log.info("更新场次: sessionId={}, availableSeats={}", session.getSessionId(), session.getAvailableSeats());
        }
        return session;
    }

    public Optional<SysSession> findById(Long id) {
        SysSession session = sessionMapper.selectById(id);
        return Optional.ofNullable(session);
    }

    public List<SysSession> findAll() {
        return sessionMapper.selectAll();
    }

    public List<SysSession> findByPage(int pageNum, int pageSize) {
        // 简化实现，不再分页，直接返回所有数据
        return sessionMapper.selectAll();
    }

    public long count() {
        return sessionMapper.selectAll().size();
    }
}
