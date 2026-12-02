package cl.edubio360.auth.config;

import cl.edubio360.auth.dto.ProfileData;
import cl.edubio360.auth.dto.UserRequest;
import cl.edubio360.auth.repository.UserRepository;
import cl.edubio360.auth.service.UserService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

@Configuration(proxyBeanMethods = false)
@Profile("mysql")
@ConditionalOnProperty(name = "edubio.demo.enabled", havingValue = "true")
public class DemoAccounts {
    @Bean
    ApplicationRunner seedDemoAccounts(UserRepository users, UserService service,
                                       @Value("${edubio.demo.password:}") String password) {
        return args -> seed(users, service, password);
    }

    static void seed(UserRepository users, UserService service, String password) {
        if (password == null || !password.matches("[!-~]{12,72}")) {
            throw new IllegalArgumentException("Define una clave local de demostracion de 12 a 72 caracteres ASCII sin espacios");
        }
        createIfMissing(users, service, "admin@duoc.cl", "ADMIN", "Administrador", password);
        createIfMissing(users, service, "estudiante@duoc.cl", "STUDENT", "Estudiante", password);
        createIfMissing(users, service, "orientador@duoc.cl", "ORIENTADOR", "Orientador", password);
    }

    private static void createIfMissing(UserRepository users, UserService service,
                                        String email, String role, String nombre, String password) {
        // Never overwrite an existing account, its role or its password.
        if (users.existsByEmailIgnoreCase(email)) return;
        service.crear(new UserRequest(email, password, role, true,
                new ProfileData(null, nombre, "Demo", "Biobío", "Concepción", null)));
    }
}
