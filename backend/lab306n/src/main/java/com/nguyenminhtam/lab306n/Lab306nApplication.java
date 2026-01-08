package com.nguyenminhtam.lab306n;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@SpringBootApplication
public class Lab306nApplication {

	public static void main(String[] args) {
		SpringApplication.run(Lab306nApplication.class, args);

	}
     // Cấu hình CORS trực tiếp
    @Bean
    public WebMvcConfigurer corsConfigurer() {
        return new WebMvcConfigurer() {
            @Override
            public void addCorsMappings(CorsRegistry registry) {
                registry.addMapping("/**")       // Cho phép tất cả endpoint
                            .allowedOrigins("http://localhost:3000") // Cho phép frontend React
                        .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                        .allowedHeaders("*");
            }
        };
    }

}
//docker run --name lab306n -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=12345tam -e POSTGRES_DB=IoT -p 5432:5432 -d postgres:16
