package cn.qiaofugui.jiankangyinshibacked.utils;

import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

@Component
public class JWTUtils {
    @Value("${jwt.secret}")
    private String secret;

    @Value("${jwt.expiration}")
    private Long expiration;

    public String generateToken(SysUser sysUser) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("userId", sysUser.getId());
        claims.put("username", sysUser.getUsername());

        return Jwts.builder()
                // 设置自定义荷载
                .claims(claims)
                // 设置主题
                .subject(sysUser.getUsername())
                // 设置签发时间
                .issuedAt(new Date())
                // 设置过期时间
                .expiration(new Date(System.currentTimeMillis() + expiration))
                // 签名算法
                .signWith(getSecretKey())
                // 创建
                .compact();

    }

    // 生成签名密钥
    private SecretKey getSecretKey() {
        // 将字符串转为 UTF_8 编码的字节数组
        byte[] bytes = secret.getBytes(StandardCharsets.UTF_8);
        return Keys.hmacShaKeyFor(bytes);
    }

    // token 校验
    public Boolean validateToken(String token) {
        try {
            // 解析 token
            Claims claims = parseToken(token);
            // 判断是否过期
            return !isTokenExpired(token);
        } catch (Exception e) {
            return false;
        }


    }

    private Claims parseToken(String token) {
        return Jwts
                // 创建 JWT 的解析器
                .parser()
                // 设置签名验证的密钥
                .verifyWith(getSecretKey())
                // 构建实例
                .build()
                // 解析 token 荷载的数据
                .parseSignedClaims(token)
                // 返回内容
                .getPayload();
    }

    private Boolean isTokenExpired(String token) {
        try {
            Claims claims = parseToken(token);
            return claims.getExpiration().before(new Date());
        } catch (Exception e) {
            return true;
        }
    }

    // 获取用户 ID
    public Long getUserId(String token) {
        Claims claims = parseToken(token);
        return claims.get("userId", Long.class);
    }
    //
    public String getUserName(String token) {
        Claims claims = parseToken(token);
        return claims.getSubject();
    }
}
