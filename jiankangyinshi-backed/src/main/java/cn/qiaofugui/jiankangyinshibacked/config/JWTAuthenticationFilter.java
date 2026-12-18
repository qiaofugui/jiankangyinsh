package cn.qiaofugui.jiankangyinshibacked.config;

import cn.qiaofugui.jiankangyinshibacked.utils.JWTUtils;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.apache.tomcat.util.http.parser.Authorization;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.Collections;

@Component
public class JWTAuthenticationFilter extends OncePerRequestFilter {
    @Autowired
    private JWTUtils JWTUtils;

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {
        // 从请求头中获取 token
        String token = request.getHeader("Authorization");
        if (StringUtils.hasText(token) && token.startsWith("Bearer ")) {
            token = token.substring(7, token.length());
            try {
                // 验证 token
                if (JWTUtils.validateToken(token)) {
                    // 解析 token 中的 id
                    Long userId = JWTUtils.getUserId(token);
                    // 解析 token 中的 username
                    String username = JWTUtils.getUserName(token);

                    // 构建 Spring Security 认证对象
                    UsernamePasswordAuthenticationToken Authorization = new UsernamePasswordAuthenticationToken(userId, null, Collections.singletonList(
                            new SimpleGrantedAuthority("ROLE_USER")
                    ));

                    // 将认证信息存入 Spring Security 的上下文
                    SecurityContextHolder.getContext().setAuthentication(Authorization);
                } else {
                    // token 无效或者过期
                    // 清除之前的认证信息
                    SecurityContextHolder.clearContext();
                    // 构建返回结果
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    response.setContentType("application/json;charset=utf-8");
                    response.getWriter().write("{\"code\": 401, \"message\": \"token 无效或者过期\"}");
                    return;
                }
            } catch (Exception e) {
                SecurityContextHolder.clearContext();
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setContentType("application/json;charset=utf-8");
                response.getWriter().write("{\"code\": 401, \"message\": \"token 认证失败\"}");
                return;
            }
        }

        filterChain.doFilter(request, response);
    }
}
