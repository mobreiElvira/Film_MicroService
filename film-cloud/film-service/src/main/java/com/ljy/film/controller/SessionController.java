package com.ljy.film.controller;

import com.ljy.film.common.PageResult;
import com.ljy.film.common.Result;
import com.ljy.film.domain.entity.SysSession;
import com.ljy.film.service.SessionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 场次控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysSession")
@RequiredArgsConstructor
public class SessionController {

    private final SessionService sessionService;

    /**
     * 分页查询场次列表
     */
    @GetMapping
    public Result<PageResult<SysSession>> findByPage(
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {
        try {
            PageResult<SysSession> result = sessionService.findByPage(pageNum, pageSize);
            return Result.success(result);
        } catch (Exception e) {
            log.error("查询场次列表失败", e);
            return Result.error(e.getMessage());
        }
    }
}
