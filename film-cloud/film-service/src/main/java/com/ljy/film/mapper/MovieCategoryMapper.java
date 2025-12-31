package com.ljy.film.mapper;

import com.ljy.film.domain.entity.SysMovieCategory;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 电影分类Mapper接口
 */
@Mapper
public interface MovieCategoryMapper {

    /**
     * 根据ID查询分类
     */
    SysMovieCategory selectById(@Param("categoryId") Long categoryId);

    /**
     * 查询所有分类
     */
    List<SysMovieCategory> selectAll();
}
