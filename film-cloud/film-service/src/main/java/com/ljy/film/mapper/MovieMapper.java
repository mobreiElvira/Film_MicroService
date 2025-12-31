package com.ljy.film.mapper;

import com.ljy.film.domain.entity.SysMovie;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 电影Mapper接口
 */
@Mapper
public interface MovieMapper {

    /**
     * 插入电影
     */
    int insert(SysMovie movie);

    /**
     * 更新电影
     */
    int update(SysMovie movie);

    /**
     * 根据ID查询电影
     */
    SysMovie selectById(@Param("movieId") Long movieId);

    /**
     * 查询所有电影
     */
    List<SysMovie> selectAll();

    /**
     * 分页查询电影
     */
    List<SysMovie> selectByPage(@Param("offset") int offset, @Param("limit") int limit);

    /**
     * 统计电影总数
     */
    long count();
}
