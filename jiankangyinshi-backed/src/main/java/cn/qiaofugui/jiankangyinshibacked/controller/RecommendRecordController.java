package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.RecommendRecord;
import cn.qiaofugui.jiankangyinshibacked.service.RecommendRecordService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.Data;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/recommend/record")
public class RecommendRecordController {
    @Autowired
    private RecommendRecordService recommendRecordService;

    @GetMapping("/today")
    public Result<RecommendRecord> getToday() {
        Long userId = getCurrentUserId();
        return Result.ok(recommendRecordService.getTodayRecommend(userId));
    }

    @PostMapping("/generate")
    public Result<RecommendRecord> generateRecommend() {
        return Result.ok(recommendRecordService.generateRecommend(getCurrentUserId()));
    }

    @PostMapping("/custom")
    public Result<RecommendRecord> generateCustom(@RequestBody(required = false) UserRequest userRequest) {
        String customRequest = userRequest == null ? null : userRequest.getUserRequest();
        return Result.ok(recommendRecordService.generateRecommend(getCurrentUserId(), customRequest));
    }

    @PostMapping("/feedback")
    public Result<?> feedback(@RequestBody FeedbackRequest feedbackRequest) {
        recommendRecordService.feedback(getCurrentUserId(), feedbackRequest.getFeedback(), feedbackRequest.getRecordId());
        return Result.ok("反馈成功");
    }

    @GetMapping("/list")
    public Result<Page<RecommendRecord>> getRecommendRecordList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam String recommend_date,
            @RequestParam(required = false) String keyword
    ) {
        Page<RecommendRecord> page = new Page<>(pageNum, pageSize);

        return Result.ok(recommendRecordService.getRecommendRecordList(page, recommend_date, keyword));
    }

    @GetMapping("/mine")
    public Result<Page<RecommendRecord>> getMyRecommendRecordList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String recommend_date
    ) {
        Page<RecommendRecord> page = new Page<>(pageNum, pageSize);
        return Result.ok(recommendRecordService.getMyRecommendRecordList(page, getCurrentUserId(), recommend_date));
    }

    // 获取用户 id
    private Long getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return (Long) principal;
    }

    @Data
    static class UserRequest {
        private String userRequest;
    }

    @Data
    static class FeedbackRequest {
        private String feedback;
        private Long recordId;
    }
}
