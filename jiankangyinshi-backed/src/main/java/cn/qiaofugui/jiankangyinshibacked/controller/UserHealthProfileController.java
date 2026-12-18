package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.UserHealthProfile;
import cn.qiaofugui.jiankangyinshibacked.service.UserHealthProfileService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/health-profile")
public class UserHealthProfileController {
    @Autowired
    private UserHealthProfileService userHealthProfileService;

    @GetMapping("/list")
    public Result<Page<UserHealthProfile>> getHealthProfileList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize
    ) {
        Page<UserHealthProfile> page = new Page<>(pageNum, pageSize);
        return Result.ok(userHealthProfileService.getUserHealthProfileList(page));
    }

    @GetMapping("/mine")
    public Result<UserHealthProfile> getUserHealthProfile() {
        return Result.ok(userHealthProfileService.getUserHealthProfile(getCurrentUserId()));
    }

    @PostMapping("/mine")
    public Result<?> saveUserHealthProfile(@RequestBody UserHealthProfile userHealthProfile) {
        userHealthProfile.setUserId(getCurrentUserId());
        userHealthProfileService.saveUserHealthProfile(userHealthProfile);
        return Result.ok("保存成功");
    }

    // 获取用户 id
    private Long getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return (Long) principal;
    }
}
