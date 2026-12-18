package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.DTO.command.UserLoginCommandDTO;
import cn.qiaofugui.jiankangyinshibacked.DTO.response.UserLoginResponseDTO;
import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import cn.qiaofugui.jiankangyinshibacked.service.SysUserService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    @Autowired
    private SysUserService sysUserService;

    @GetMapping("/test")
    public String test() {
        return "test";
    }

    @PostMapping("/login")
    public Result<?> login(@Valid @RequestBody UserLoginCommandDTO request) {
        UserLoginResponseDTO responseDTO = sysUserService.login(request.getUsername(), request.getPassword());
        return Result.ok(responseDTO);
    }

    @PutMapping("/profile")
    public Result<?> updateProfile(@RequestBody SysUser sysUser) {
        sysUserService.updateProfile(getCurrentUserId(), sysUser);
        return Result.ok("修改成功");
    }

    // 获取用户 id
    private Long getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return (Long) principal;
    }
}
