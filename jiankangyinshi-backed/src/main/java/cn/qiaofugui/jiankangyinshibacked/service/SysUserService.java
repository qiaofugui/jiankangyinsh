package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.DTO.command.UserRestPwdCommandDTO;
import cn.qiaofugui.jiankangyinshibacked.DTO.response.UserLoginResponseDTO;
import cn.qiaofugui.jiankangyinshibacked.common.ResultCode;
import cn.qiaofugui.jiankangyinshibacked.entity.SysMenu;
import cn.qiaofugui.jiankangyinshibacked.entity.SysRole;
import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import cn.qiaofugui.jiankangyinshibacked.entity.SysUserRole;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysMenuMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysRoleMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysUserMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysUserRoleMapper;
import cn.qiaofugui.jiankangyinshibacked.utils.JWTUtils;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collector;
import java.util.stream.Collectors;

@Service
public class SysUserService {
    @Autowired
    private SysUserMapper sysUserMapper;
    @Autowired
    private SysRoleMapper sysRoleMapper;
    @Autowired
    private SysMenuMapper sysMenuMapper;
    @Autowired
    private SysUserRoleMapper sysUserRoleMapper;
    @Autowired
    private JWTUtils JWTUtils;

    public UserLoginResponseDTO login(String username, String password) {
        // 构建查询条件
        LambdaQueryWrapper<SysUser> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(SysUser::getUsername, username).eq(SysUser::getPassword, password);
        // 调用 Mybatis api 查询
        SysUser sysUser = sysUserMapper.selectOne(queryWrapper);
        if (sysUser == null) {
            // 抛出异常
            throw new BusionessException("用户名或密码错误", ResultCode.ERROR.getCode());
        }
        if (sysUser.getStatus().equals(1)) {
            throw new BusionessException("用户未启用，请联系管理员", ResultCode.ERROR.getCode());
        }

        // 查询角色
        List<String> roles = sysRoleMapper.selectRoleKeysByUserId(sysUser.getId());
        sysUser.setRoles(roles);

        // 查询菜单
        List<SysMenu> menus = sysMenuMapper.selectMenusByUserId(sysUser.getId());
        sysUser.setMenus(buildMenus(menus, 0L));

        // 生成 token
        String token = JWTUtils.generateToken(sysUser);

        UserLoginResponseDTO responseDTO = new UserLoginResponseDTO();
        responseDTO.setMenus(convertMenuToDTO(menus, 0L));
        responseDTO.setToken(token);
        responseDTO.setUserInfo(convertUserInfoToDTO(sysUser));

        return responseDTO;
    }

    // 构建菜单树
    private List<SysMenu> buildMenus(List<SysMenu> menus, Long parentId) {
        return menus.stream()
                // 只保留当前父节点下的子菜单
                .filter(m -> parentId.equals(m.getParentId()))
                // 递归：为每一个菜单设置子菜单
                .peek(m -> m.setChildren(buildMenus(menus, m.getId())))
                // 排序
                .sorted(Comparator.comparingInt(m -> m.getSort() == null ? 0 : m.getSort()))
                // 转换为列表
                .collect(Collectors.toList());
    }

    // 转换菜单列表为 DTO 列表
    private List<UserLoginResponseDTO.Menu> convertMenuToDTO(List<SysMenu> menus, Long parentId) {
        List<UserLoginResponseDTO.Menu> menusDTO = new ArrayList<>();
        for (SysMenu menu : menus) {
            if (!parentId.equals(menu.getParentId())) {
                continue;
            }

            UserLoginResponseDTO.Menu menuDTO = new UserLoginResponseDTO.Menu();
            menuDTO.setId(menu.getId());
            menuDTO.setParentId(menu.getParentId());
            menuDTO.setMenuName(menu.getMenuName());
            menuDTO.setPath(menu.getPath());
            menuDTO.setComponent(menu.getComponent());
            menuDTO.setIcon(menu.getIcon());
            menuDTO.setSort(menu.getSort());
            menuDTO.setMenuType(menu.getMenuType());
            menuDTO.setPermission(menu.getPermission());
            menuDTO.setVisible(menu.getVisible());
            menuDTO.setStatus(menu.getStatus());
            menuDTO.setCreateTime(menu.getCreateTime());
            menuDTO.setUpdateTime(menu.getUpdateTime());
            menuDTO.setChildren(convertMenuToDTO(menus, menu.getId()));
            menusDTO.add(menuDTO);
        }

        menusDTO.sort(Comparator.comparingInt(menu -> menu.getSort() == null ? 0 : menu.getSort()));
        return menusDTO;
    }

    // 处理用户的数据
    private UserLoginResponseDTO.UserInfo convertUserInfoToDTO(SysUser sysUser) {
        UserLoginResponseDTO.UserInfo userInfo = new UserLoginResponseDTO.UserInfo();
        userInfo.setId(sysUser.getId());
        userInfo.setUsername(sysUser.getUsername());
        userInfo.setNickname(sysUser.getNickname());
        userInfo.setPhone(sysUser.getPhone());
        userInfo.setEmail(sysUser.getEmail());
        userInfo.setAvatar(sysUser.getAvatar());
        userInfo.setGender(sysUser.getGender());
        userInfo.setStatus(sysUser.getStatus());
        userInfo.setCreateTime(sysUser.getCreateTime());
        userInfo.setUpdateTime(sysUser.getUpdateTime());
        userInfo.setRoles(sysUser.getRoles());
        return userInfo;
    }

    // 分页查询用户列表
    public Page<SysUser> userList(Page<SysUser> page, String keyword, String status) {
        // 构建查询条件
        LambdaQueryWrapper<SysUser> queryWrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            queryWrapper.and(w -> w.like(SysUser::getUsername, keyword)
                    .or().like(SysUser::getNickname, keyword)
                    .or().like(SysUser::getPhone, keyword));
        }
        if (StringUtils.hasText(status)) {
            queryWrapper.eq(SysUser::getStatus, status);
        }
        queryWrapper.orderByDesc(SysUser::getCreateTime);
        Page<SysUser> result = sysUserMapper.selectPage(page, queryWrapper);
        return result;
    }

    // 添加用户
    public void addUser(SysUser user, String roleKey) {
        // 构建查询条件
        LambdaQueryWrapper<SysUser> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(SysUser::getUsername, user.getUsername());
        // 调用 Mybatis api 查询
        Long cont = sysUserMapper.selectCount(queryWrapper);
        if (cont > 0) {
            // 抛出异常
            throw new BusionessException("用户名已存在", ResultCode.ERROR.getCode());
        }

        user.setPassword("123456");
        // 插入用户
        sysUserMapper.insert(user);
        // 关联角色
        assignRole(user.getId(), roleKey);
    }

    // 关联角色
    public void assignRole(Long userId, String roleKey) {
        SysRole role = sysRoleMapper.selectOne(new LambdaQueryWrapper<SysRole>().eq(SysRole::getRoleKey, roleKey));
        if (role == null) {
            // 抛出异常
            throw new BusionessException("角色不存在", ResultCode.ERROR.getCode());
        }

        SysUserRole userRole = new SysUserRole();
        userRole.setUserId(userId);
        userRole.setRoleId(role.getId());

        sysUserRoleMapper.insert(userRole);
    }

    // 修改用户
    public void updateSysUser(SysUser user, String roleKey) {
        SysUser sysUser = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getUsername, user.getUsername()));

        if (sysUser == null) {
            throw new BusionessException("用户不存在", ResultCode.ERROR.getCode());
        }

        // 更新用户信息
        sysUser.setNickname(user.getNickname());
        sysUser.setPhone(user.getPhone());
        sysUser.setEmail(user.getEmail());
        sysUser.setGender(user.getGender());
        sysUser.setStatus(user.getStatus());
        // 更新用户
        sysUserMapper.updateById(sysUser);

        // 更新角色信息
        SysRole role = sysRoleMapper.selectOne(new LambdaQueryWrapper<SysRole>().eq(SysRole::getRoleKey, roleKey));
        if (role == null) {
            // 抛出异常
            throw new BusionessException("角色不存在", ResultCode.ERROR.getCode());
        }
        // 先删除
        sysUserRoleMapper.delete(new LambdaQueryWrapper<SysUserRole>().eq(SysUserRole::getUserId, user.getId()));
        // 再关联
        assignRole(user.getId(), roleKey);
    }

    // 删除用户
    public void delSysUser(Long userId) {
        SysUser sysUser = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getId, userId));
        if (sysUser == null) {
            throw new BusionessException("用户不存在", ResultCode.ERROR.getCode());
        }
        // 逻辑删除
        sysUserMapper.deleteById(userId);
        // 物理删除 sys_user_role 表中的关联数据
        sysUserRoleMapper.delete(new LambdaQueryWrapper<SysUserRole>().eq(SysUserRole::getUserId, userId));
    }

    // 重置密码
    public void restPwd(Long userId, UserRestPwdCommandDTO request) {
        SysUser sysUser = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getId, userId));
        if (sysUser == null) {
            throw new BusionessException("用户不存在", ResultCode.ERROR.getCode());
        }

        if (!Objects.equals(sysUser.getPassword(), request.getCurrentPwd())) {
            throw new BusionessException("当前密码验证失败", ResultCode.ERROR.getCode());
        }

        sysUser.setPassword(request.getNewPwd());
        sysUserMapper.updateById(sysUser);
    }

    // 修改用户
    public void updateProfile(Long userId, SysUser user) {
        SysUser sysUser = sysUserMapper.selectById(userId);
        if (sysUser == null) {
            throw new BusionessException("用户不存在");
        }
        // 更新用户信息
        sysUser.setNickname(user.getNickname());
        sysUser.setPhone(user.getPhone());
        sysUser.setEmail(user.getEmail());
        sysUser.setGender(user.getGender());
        sysUser.setAvatar(user.getAvatar());
        sysUserMapper.updateById(sysUser);
    }
}
