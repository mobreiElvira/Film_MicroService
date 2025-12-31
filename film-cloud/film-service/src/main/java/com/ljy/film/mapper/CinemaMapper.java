package com.ljy.film.mapper;

import com.ljy.film.domain.entity.SysCinema;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 影院Mapper接口
 */
@Mapper
public interface CinemaMapper {

    /**
     * 根据ID查询影院
     */
    SysCinema selectById(@Param("cinemaId") Long cinemaId);

    /**
     * 查询所有影院
     */
    List<SysCinema> selectAll();
}
