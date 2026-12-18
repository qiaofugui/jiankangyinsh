package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.DietPlan;
import cn.qiaofugui.jiankangyinshibacked.service.DietPlanService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/diet-plan")
public class DietPlanController {
    @Autowired
    private DietPlanService dietPlanService;

    @GetMapping("/list")
    public Result<Page<DietPlan>> getDietPlanList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String plan_date,
            @RequestParam(required = false) String keyword
    ) {
        Page<DietPlan> page = new Page<>(pageNum, pageSize);
        return Result.ok(dietPlanService.getDietPlanList(page, plan_date, keyword));
    }

    @PostMapping("/from-recommend/{recordId}")
    public Result<DietPlan> fromRecommend(@PathVariable Long recordId) {
        return Result.ok(dietPlanService.fromRecommend(getCurrentUserId(), recordId));
    }

    @GetMapping("/{id}")
    public Result<DietPlan> getDietPlanDetail(@PathVariable Long id) {
        return Result.ok(dietPlanService.getDietPlanDetail(id));
    }

    @DeleteMapping("/{id}")
    public Result<?> deleteDietPlan(@PathVariable Long id) {
        dietPlanService.deleteDietPlan(getCurrentUserId(), id);
        return Result.ok("删除成功");
    }

    @GetMapping("/my")
    public Result<Page<DietPlan>> getMyDietPlanList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String plan_date
    ) {
        Page<DietPlan> page = new Page<>(pageNum, pageSize);
        return Result.ok(dietPlanService.getMyDietPlanList(page, getCurrentUserId(), plan_date));
    }

    @PostMapping("/ai-generate")
    public Result<DietPlan> aiGenerate(@RequestBody Map<String, String> body, @RequestParam(defaultValue = "false") boolean preview) {
        String foodDescription = body.get("foodDescription");
        return Result.ok(dietPlanService.aiGenerate(getCurrentUserId(), foodDescription, preview));
    }

    @PostMapping("/add")
    public Result<?> addDietPlan(@RequestBody DietPlan dietPlan) {
        dietPlan.setUserId(getCurrentUserId());
        dietPlanService.addDietPlan(dietPlan);
        return Result.ok("创建成功");
    }

    @PutMapping("/{id}/complete")
    public Result<?> completeDietPlan(@PathVariable Long id) {
        dietPlanService.completeDietPlan(getCurrentUserId(), id);
        return Result.ok("标记完成");
    }

    // 获取用户 id
    private Long getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return (Long) principal;
    }


}
