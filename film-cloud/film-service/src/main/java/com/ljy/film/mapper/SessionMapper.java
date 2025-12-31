package com.ljy.film.mapper;

import com.ljy.film.domain.entity.SysSession;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 场次Mapper接口
 */
@Mapper
public interface SessionMapper {

    /**
     * 插入场次
     */
    int insert(SysSession session);

    /**
     * 更新场次
     */
    int update(SysSession session);

    /**
     * 根据ID查询场次
     */
    SysSession selectById(@Param("sessionId") Long sessionId);

    /**
     * 根据电影ID查询场次列表
     */
    List<SysSession> selectByMovieId(@Param("movieId") Long movieId);

    /**
     * 查询所有场次
     */
    List<SysSession> selectAll();
}
