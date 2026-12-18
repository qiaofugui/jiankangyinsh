package cn.qiaofugui.jiankangyinshibacked.controller;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import cn.qiaofugui.jiankangyinshibacked.common.ResultCode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/common")
public class CommonController {
    @Value("${file.upload-path}")
    private String uploadPath;

    @PostMapping("/upload")
    public Result<?> upload(@RequestParam(value = "file") List<MultipartFile> files) throws IOException {
        if (files == null || files.isEmpty() || files.stream().anyMatch(file -> file == null || file.isEmpty())) {
            return Result.error(ResultCode.SYSTEM_ERROR.getCode(), "上传文件不能为空", null);
        }

        Path uploadDirectory = Path.of(uploadPath).toAbsolutePath().normalize();
        Files.createDirectories(uploadDirectory);
        List<String> urls = new ArrayList<>(files.size());
        for (MultipartFile file : files) {
            String originalFilename = file.getOriginalFilename();
            String safeFilename = originalFilename == null ? "file" : originalFilename.replace('\\', '/');
            safeFilename = safeFilename.substring(safeFilename.lastIndexOf('/') + 1);
            if (safeFilename.isBlank()) {
                safeFilename = "file";
            }
            int extensionIndex = safeFilename.lastIndexOf('.');
            String fileSuffix = extensionIndex > 0 ? safeFilename.substring(extensionIndex) : "";
            String baseName = extensionIndex > 0 ? safeFilename.substring(0, extensionIndex) : safeFilename;
            String storedFilename = baseName + "_" + UUID.randomUUID().toString().replace("-", "") + fileSuffix;

            file.transferTo(uploadDirectory.resolve(storedFilename).toFile());
            urls.add(uploadPath + storedFilename);
        }

        return Result.ok(String.join(",", urls));
    }
}
