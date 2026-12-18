package cn.qiaofugui.jiankangyinshibacked.config;

import jakarta.servlet.DispatcherType;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.context.annotation.Bean;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {
    @Autowired
    private JWTAuthenticationFilter JWTAuthenticationFilter;


    // 不需要认证的接口
    private static final String[] PUBLIC_PATH = {
            "/api/auth/test",
            "/api/auth/login",
            "/uploads/**",
    };

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) {
        http
                // 禁用 CSRF（无状态 JWT）
                .csrf(AbstractHttpConfigurer::disable)
                .exceptionHandling(exception -> exception.authenticationEntryPoint((request, response, authException) -> {
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    response.setContentType("application/json;charset=utf-8");
                    response.getWriter().write("{\"code\": 401, \"message\": \"未授权，请先登录\"}");
                }))
                // 配置会话管理策略
                .sessionManagement(session ->
                        // 所有认证请求需要通过 JTW 进行传递
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                // 配置请求授权的规则
                .authorizeHttpRequests(authorize ->
                        // 放行容器内部的错误分派，避免真实异常被覆盖成未登录
                        authorize.dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                                // 对 PUBLIC_PATH 路径进行放行，允许所有用户访问（包括未认证用户）
                                .requestMatchers(PUBLIC_PATH).permitAll()
                                // 其他所有请求都需要通过 JWT 认证
                                .anyRequest().authenticated())
                // 条件 JWT 认证过滤器
                .addFilterBefore(JWTAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        // 构建返回实例，包含所有配置的安全过滤规则
        return http.build();
    }
}
