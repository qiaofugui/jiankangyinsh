package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodRecipe;
import cn.qiaofugui.jiankangyinshibacked.service.FoodRecipeService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/food-recipe")
public class FoodRecipeController {
    @Autowired
    private FoodRecipeService foodRecipeService;

    @GetMapping("/list")
    public Result<Page<FoodRecipe>> getFoodRecipeList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String mealType
    ) {
        Page<FoodRecipe> page = new Page<>(pageNum, pageSize);

        return Result.ok(foodRecipeService.getFoodRecipeList(page, keyword, mealType));
    }

    @PostMapping("/add")
    public Result<?> addFoodRecipe(@RequestBody FoodRecipe foodRecipe) {
        foodRecipeService.addFoodRecipe(foodRecipe);
        return Result.ok("添加成功");
    }

    @PutMapping("/update")
    public Result<?> updateFoodRecipe(@RequestBody FoodRecipe foodRecipe) {
        foodRecipeService.updateFoodRecipe(foodRecipe);
        return Result.ok("更新成功");
    }

    @DeleteMapping("/del/{id}")
    public Result<?> deleteFoodRecipe(@PathVariable Long id) {
        foodRecipeService.deleteFoodRecipe(id);
        return Result.ok("删除成功");
    }

    @GetMapping("/{id}")
    public Result<FoodRecipe> getFoodRecipe(@PathVariable Long id) {
        return Result.ok(foodRecipeService.getFoodRecipeById(id));
    }
}
