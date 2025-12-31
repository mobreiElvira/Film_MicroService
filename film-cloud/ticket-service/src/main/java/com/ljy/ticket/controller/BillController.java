package com.ljy.ticket.controller;

import com.ljy.ticket.common.PageResult;
import com.ljy.ticket.common.Result;
import com.ljy.ticket.domain.dto.CreateBillRequest;
import com.ljy.ticket.domain.entity.SysBill;
import com.ljy.ticket.service.BillService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

/**
 * 订单控制器
 */
@Slf4j
@RestController
@RequestMapping("/sysBill")
@RequiredArgsConstructor
public class BillController {

    private final BillService billService;

    /**
     * 创建订单
     */
    @PostMapping
    public Result<SysBill> createBill(@RequestBody CreateBillRequest request) {
        try {
            SysBill bill = billService.createBill(request);
            return Result.success(bill);
        } catch (Exception e) {
            log.error("创建订单失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 查询用户订单列表
     */
    @GetMapping
    public Result<PageResult<SysBill>> findByUserId(
            @RequestParam Long userId,
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {
        try {
            PageResult<SysBill> result = billService.findByUserId(userId, pageNum, pageSize);
            return Result.success(result);
        } catch (Exception e) {
            log.error("查询订单列表失败", e);
            return Result.error(e.getMessage());
        }
    }

    /**
     * 根据ID查询订单
     */
    @GetMapping("/{billId}")
    public Result<SysBill> findById(@PathVariable Long billId) {
        try {
            SysBill bill = billService.findById(billId);
            return Result.success(bill);
        } catch (Exception e) {
            log.error("查询订单详情失败", e);
            return Result.error(e.getMessage());
        }
    }
}
