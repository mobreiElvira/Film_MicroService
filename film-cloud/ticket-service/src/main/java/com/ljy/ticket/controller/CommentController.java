package com.ljy.ticket.controller;

import com.ljy.ticket.common.Result;
import com.ljy.ticket.domain.entity.SysComment;
import com.ljy.ticket.service.CommentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 评论控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysComment")
@RequiredArgsConstructor
public class CommentController {

    private final CommentService commentService;

    /**
     * 创建评论
     */
    @PostMapping
    public Result<SysComment> createComment(@RequestBody SysComment comment) {
        try {
            SysComment result = commentService.createComment(comment);
            return Result.success(result);
        } catch (Exception e) {
            log.error("创建评论失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 查询电影的所有评论
     */
    @GetMapping("/all/{movieId}")
    public Result<List<SysComment>> findByMovieId(@PathVariable Long movieId) {
        try {
            List<SysComment> comments = commentService.findByMovieId(movieId);
            return Result.success(comments);
        } catch (Exception e) {
            log.error("查询评论列表失败", e);
            return Result.error(e.getMessage());
        }
    }
}
