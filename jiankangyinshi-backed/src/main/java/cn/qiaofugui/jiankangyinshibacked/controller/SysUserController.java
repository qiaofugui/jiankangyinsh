package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.DTO.command.UserAddCommandDTO;
import cn.qiaofugui.jiankangyinshibacked.DTO.command.UserRestPwdCommandDTO;
import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysMenuMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysRoleMapper;
import cn.qiaofugui.jiankangyinshibacked.service.SysUserService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/user")
public class SysUserController {
    @Autowired
    private SysUserService sysUserService;
    @Autowired
    private SysRoleMapper sysRoleMapper;
    @Autowired
    private SysMenuMapper sysMenuMapper;

    @GetMapping("/list")
    public Result<Page<SysUser>> getSysUserList(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status
    ) {
        // 构建分页对象，设置当前页和每页数量
        Page<SysUser> page = new Page<>(pageNum, pageSize);
        Page<SysUser> result = sysUserService.userList(page, keyword, status);
        // 处理用户数据
        result.getRecords().forEach(u -> {
            u.setPassword(null);
            u.setRoles(sysRoleMapper.selectRoleKeysByUserId(u.getId()));
            // u.setMenus(sysMenuMapper.selectMenusByUserId(u.getId()));
        });
        return Result.ok(result);
    }

    @PostMapping("/add")
    public Result<UserAddCommandDTO> addSysUser(@Validated @RequestBody UserAddCommandDTO request) {
        sysUserService.addUser(request.getUser(), request.getRoleKey());
        return Result.ok();
    }

    @PutMapping("/put")
    public Result<UserAddCommandDTO> updateSysUser(@Validated @RequestBody UserAddCommandDTO request) {
        sysUserService.updateSysUser(request.getUser(), request.getRoleKey());
        return Result.ok();
    }

    @DeleteMapping("/del/{id}")
    public Result<?> deleteSysUser(@PathVariable Long id) {
        sysUserService.delSysUser(id);
        return Result.ok("删除成功");
    }

    @PostMapping("/rest-pwd/{id}")
    public Result<?> restPwd(@PathVariable Long id, @Validated @RequestBody UserRestPwdCommandDTO request) {
        sysUserService.restPwd(id, request);
        return Result.ok("密码重置成功");
    }

}
