package com.ljy.ticket.repository;

import com.ljy.ticket.domain.entity.SysComment;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

/**
 * 评论仓储
 */
@Repository
public class CommentRepository {

    private final Map<Long, SysComment> comments = new ConcurrentHashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);

    public SysComment save(SysComment comment) {
        if (comment.getCommentId() == null) {
            comment.setCommentId(idGenerator.getAndIncrement());
            comment.setCreateTime(LocalDateTime.now());
        }
        comments.put(comment.getCommentId(), comment);
        return comment;
    }

    public List<SysComment> findByMovieId(Long movieId) {
        return comments.values().stream()
                .filter(comment -> comment.getMovieId().equals(movieId))
                .sorted(Comparator.comparing(SysComment::getCreateTime).reversed())
                .collect(Collectors.toList());
    }
}
