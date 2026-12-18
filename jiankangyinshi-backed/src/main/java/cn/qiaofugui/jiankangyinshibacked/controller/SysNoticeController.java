package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.SysNotice;
import cn.qiaofugui.jiankangyinshibacked.service.SysNoticeService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/notice")
public class SysNoticeController {
    @Autowired
    private SysNoticeService sysNoticeService;

    @GetMapping("/list")
    public Result<Page<SysNotice>> getNoticeList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Integer status
    ) {
        Page<SysNotice> page = new Page<>(pageNum, pageSize);
        return Result.ok(sysNoticeService.getNoticeList(page, keyword, status));
    }

    @PostMapping("/add")
    public Result<?> addNotice(@RequestBody SysNotice sysNotice) {
        sysNoticeService.addNotice(sysNotice);
        return Result.ok("添加成功");
    }

    @PutMapping("/update")
    public Result<?> updateNotice(@RequestBody SysNotice sysNotice) {
        sysNoticeService.updateNotice(sysNotice);
        return Result.ok("编辑成功");
    }

    @DeleteMapping("/{id}")
    public Result<?> deleteNotice(@PathVariable Long id) {
        sysNoticeService.deleteNotice(id);
        return Result.ok("删除成功");
    }

    @GetMapping("/{id}")
    public Result<SysNotice> getNotice(@PathVariable Long id) {
        return Result.ok(sysNoticeService.getSysNoticeById(id));
    }

    @GetMapping("/active")
    public Result<List<SysNotice>> getActiveNotice() {
        return Result.ok(sysNoticeService.getActiveNotice());
    }
}
