package cn.qiaofugui.jiankangyinshibacked.DTO.command;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class UserRestPwdCommandDTO {
    @NotBlank(message = "当前密码不能为空")
    private String currentPwd;
    @NotBlank(message = "新密码不能为空")
    private String newPwd;
}

