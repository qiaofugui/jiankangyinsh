package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodInfo;
import cn.qiaofugui.jiankangyinshibacked.service.FoodInfoService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/food-info")
public class FoodInfoController {
    @Autowired
    private FoodInfoService foodInfoService;

    @GetMapping("/list")
    public Result<Page<FoodInfo>> getFoodInfoList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String keyword
    ) {
        Page<FoodInfo> page = new Page<>(pageNum, pageSize);
        return Result.ok(foodInfoService.foodInfoList(page, keyword));
    }

    @PostMapping("/add")
    public Result<?> addFoodInfo(@RequestBody FoodInfo foodInfo) {
        foodInfoService.addFoodInfo(foodInfo);
        return Result.ok("新增成功");
    }

    @PutMapping("/update")
    public Result<?> updateFoodInfo(@RequestBody FoodInfo foodInfo) {
        foodInfoService.updateFoodInfo(foodInfo);
        return Result.ok("更新成功");
    }

    @GetMapping("/{id}")
    public Result<FoodInfo> getFoodInfo(@PathVariable Long id) {
        return Result.ok(foodInfoService.getFoodInfoById(id));
    }

    @DeleteMapping("/del/{id}")
    public Result<?> deleteFoodInfo(@PathVariable Long id) {
        foodInfoService.deleteFoodInfoById(id);
        return Result.ok("删除成功");
    }
}
