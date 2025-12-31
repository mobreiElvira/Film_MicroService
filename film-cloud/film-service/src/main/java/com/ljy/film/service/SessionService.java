package com.ljy.film.service;

import com.ljy.film.common.PageResult;
import com.ljy.film.domain.entity.SysSession;
import com.ljy.film.repository.SessionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 场次服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SessionService {

    private final SessionRepository sessionRepository;

    /**
     * 分页查询场次
     */
    public PageResult<SysSession> findByPage(int pageNum, int pageSize) {
        long total = sessionRepository.count();
        List<SysSession> list = sessionRepository.findByPage(pageNum, pageSize);
        return new PageResult<>(total, list);
    }

    /**
     * 根据ID查询场次
     */
    public SysSession findById(Long sessionId) {
        return sessionRepository.findById(sessionId)
                .orElseThrow(() -> new RuntimeException("场次不存在"));
    }
}
