package com.micropay.usuarios.config;

import com.micropay.usuarios.repository.InMemoryUserRepository;
import com.micropay.usuarios.repository.UserRepository;
import com.micropay.usuarios.service.UserService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class AppConfig {

    @Bean
    public UserRepository userRepository() {
        return new InMemoryUserRepository();
    }

    @Bean
    public UserService userService(UserRepository repo) {
        return new UserService(repo);
    }
}
