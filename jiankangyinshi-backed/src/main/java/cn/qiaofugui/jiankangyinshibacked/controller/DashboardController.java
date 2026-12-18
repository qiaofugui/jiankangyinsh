package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.*;
import cn.qiaofugui.jiankangyinshibacked.mapper.*;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {
    private static final DateTimeFormatter DAY_LABEL = DateTimeFormatter.ofPattern("MM-dd");

    @Autowired
    private SysUserMapper sysUserMapper;

    @Autowired
    private FoodInfoMapper foodInfoMapper;

    @Autowired
    private FoodRecipeMapper foodRecipeMapper;

    @Autowired
    private RecommendRecordMapper recommendRecordMapper;

    @Autowired
    private UserHealthProfileMapper userHealthProfileMapper;

    @Autowired
    private FoodCategoryMapper foodCategoryMapper;

    @Autowired
    private DietPlanMapper dietPlanMapper;

    @Autowired
    private DietPlanItemMapper dietPlanItemMapper;

    @GetMapping("/admin/stats")
    @PreAuthorize("@sysRoleMapper.selectRoleKeysByUserId(authentication.principal).contains('ADMIN')")
    public Result<Map<String, Object>> adminStats() {
        LocalDate today = LocalDate.now();
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("userCount", sysUserMapper.selectCount(null));
        data.put("foodCount", foodInfoMapper.selectCount(null));
        data.put("recipeCount", foodRecipeMapper.selectCount(null));
        data.put("todayRecommendCount", recommendCount(today));
        data.put("todayNewUsers", sysUserMapper.selectCount(new LambdaQueryWrapper<SysUser>()
                .apply("DATE(create_time) = {0}", today.toString())));
        data.put("profileCount", userHealthProfileMapper.selectCount(null));
        return Result.ok(data);
    }

    @GetMapping("/admin/charts")
    @PreAuthorize("@sysRoleMapper.selectRoleKeysByUserId(authentication.principal).contains('ADMIN')")
    public Result<Map<String, Object>> adminCharts() {
        LocalDate today = LocalDate.now();
        List<Map<String, Object>> trend = new ArrayList<>();
        for (int i = 6; i >= 0; i--) {
            LocalDate day = today.minusDays(i);
            Map<String, Object> point = new LinkedHashMap<>();
            point.put("date", day.format(DAY_LABEL));
            point.put("count", recommendCount(day));
            trend.add(point);
        }

        List<Map<String, Object>> distribution = new ArrayList<>();
        for (FoodCategory category : foodCategoryMapper.selectList(null)) {
            long count = foodInfoMapper.selectCount(new LambdaQueryWrapper<FoodInfo>()
                    .eq(FoodInfo::getCategoryId, category.getId()));
            if (count > 0) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("name", category.getCategoryName());
                item.put("value", count);
                distribution.add(item);
            }
        }

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("recommendTrend", trend);
        data.put("categoryDistribution", distribution);
        return Result.ok(data);
    }

    private long recommendCount(LocalDate day) {
        return recommendRecordMapper.selectCount(new LambdaQueryWrapper<RecommendRecord>()
                .apply("DATE(create_time) = {0}", day.toString()));
    }

    @GetMapping("/user/overview")
    public Result<Map<String, Object>> userOverview() {
        Long userId = (Long) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        List<DietPlan> todayPlans = dietPlanMapper.selectList(new LambdaQueryWrapper<DietPlan>()
                .eq(DietPlan::getUserId, userId)
                .eq(DietPlan::getPlanDate, LocalDate.now()));
        BigDecimal calories = BigDecimal.ZERO;
        long todayFoodCount = 0;
        for (DietPlan plan : todayPlans) {
            List<DietPlanItem> items = dietPlanItemMapper.selectList(new LambdaQueryWrapper<DietPlanItem>()
                    .eq(DietPlanItem::getPlanId, plan.getId()));
            todayFoodCount += items.size();
            for (DietPlanItem item : items) {
                if (item.getCalories() != null) {
                    calories = calories.add(item.getCalories());
                }
            }
        }
        UserHealthProfile profile = userHealthProfileMapper.selectOne(new LambdaQueryWrapper<UserHealthProfile>()
                .eq(UserHealthProfile::getUserId, userId));
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("todayCalories", calories.setScale(0, RoundingMode.HALF_UP));
        data.put("todayPlanCount", todayPlans.size());
        data.put("todayFoodCount", todayFoodCount);
        data.put("hasProfile", profile != null);
        data.put("targetCalories", profile == null || profile.getTargetCalories() == null ? 0 : profile.getTargetCalories());
        data.put("recommendCount", recommendRecordMapper.selectCount(new LambdaQueryWrapper<RecommendRecord>()
                .eq(RecommendRecord::getUserId, userId)));
        data.put("planTotal", dietPlanMapper.selectCount(new LambdaQueryWrapper<DietPlan>()
                .eq(DietPlan::getUserId, userId)));
        return Result.ok(data);
    }
}
