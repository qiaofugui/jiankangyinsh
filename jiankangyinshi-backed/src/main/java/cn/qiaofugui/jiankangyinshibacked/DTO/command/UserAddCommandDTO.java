package cn.qiaofugui.jiankangyinshibacked.DTO.command;

import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class UserAddCommandDTO {
    private SysUser user;
    @NotBlank(message = "角色不能为空")
    private String roleKey;
}
