package com.ljy.ticket.domain.dto;

import com.ljy.ticket.domain.entity.SysBill;
import lombok.Data;

/**
 * 创建订单请求 DTO
 */
@Data
public class CreateBillRequest {

    private SysBill sysBill;

    private String sessionSeats;
}
