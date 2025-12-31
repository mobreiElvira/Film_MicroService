package com.ljy.ticket.service;

import com.ljy.ticket.domain.entity.SysComment;
import com.ljy.ticket.repository.CommentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 评论服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CommentService {

    private final CommentRepository commentRepository;

    /**
     * 创建评论
     */
    public SysComment createComment(SysComment comment) {
        comment = commentRepository.save(comment);

        log.info("创建评论成功: {}", comment.getCommentId());

        return comment;
    }

    /**
     * 查询电影的所有评论
     */
    public List<SysComment> findByMovieId(Long movieId) {
        return commentRepository.findByMovieId(movieId);
    }
}
