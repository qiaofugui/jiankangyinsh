package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodCategory;
import cn.qiaofugui.jiankangyinshibacked.service.FoodCategoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/food/category")
public class FoodCategoryController {
    @Autowired
    FoodCategoryService foodCategoryService;

    @GetMapping("/tree")
    public Result<List<FoodCategory>> getFoodCategoryTree() {
        return Result.ok(foodCategoryService.getFoodCategoryList());
    }

    @PostMapping("/add")
    public Result<?> addFoodCategory(@RequestBody FoodCategory foodCategory) {
        foodCategoryService.addFoodCategory(foodCategory);
        return Result.ok("新增成功");
    }

    @PutMapping("/update")
    public Result<?> updateFoodCategory(@RequestBody FoodCategory foodCategory) {
        foodCategoryService.updateFoodCategory(foodCategory);
        return Result.ok("修改成功");
    }

    @DeleteMapping("/del/{id}")
    public Result<?> deleteFoodCategory(@PathVariable Long id) {
        foodCategoryService.deleteFoodCategory(id);
        return Result.ok("删除成功");
    }
}
