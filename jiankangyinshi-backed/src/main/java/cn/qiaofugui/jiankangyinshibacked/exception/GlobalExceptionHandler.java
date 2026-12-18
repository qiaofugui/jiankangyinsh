package cn.qiaofugui.jiankangyinshibacked.exception;

import cn.qiaofugui.jiankangyinshibacked.common.Result;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.List;
import java.util.stream.Collectors;

@RestControllerAdvice
public class GlobalExceptionHandler {
    // 参数的异常
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public Result<?> handleValidException(MethodArgumentNotValidException e) {
        // 从异常中获取所有的字段错误信息
        List<FieldError> fieldErrors = e.getBindingResult().getFieldErrors();

        // 构建错误信息
        String message = fieldErrors.stream()
                .map(error -> error.getField() + ": " + error.getDefaultMessage())
                .collect(Collectors.joining(", "));
        // 返回错误码
        return Result.error(400, message,null);
    }

    // 业务的异常
    @ExceptionHandler(BusionessException.class)
    public Result<?> handleBusionessException(BusionessException e) {
        return Result.error(e.getCode(), e.getMessage(),null);
    }
}
