package cl.edubio360.academic.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.PathItem;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import io.swagger.v3.oas.models.servers.Server;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration(proxyBeanMethods = false)
public class OpenApiConfig {
    private static final String BEARER = "bearerAuth";

    @Bean
    OpenAPI serviceOpenApi() {
        return new OpenAPI()
                .servers(List.of(new Server().url("/").description("API del servidor actual")))
                .components(new Components().addSecuritySchemes(BEARER,
                        new SecurityScheme().type(SecurityScheme.Type.HTTP)
                                .scheme("bearer").bearerFormat("JWT")))
                .addSecurityItem(new SecurityRequirement().addList(BEARER));
    }

    // The Gateway enforces access; this only documents its normal EP3 policy.
    @Bean
    OpenApiCustomizer publicOperations() {
        return api -> {
            if (api.getPaths() == null) return;
            api.getPaths().forEach((path, item) ->
                    item.readOperationsMap().forEach((method, operation) -> {
                        if (isPublic(path, method)) operation.setSecurity(List.of());
                    }));
        };
    }

    private static boolean isPublic(String path, PathItem.HttpMethod method) {
        return (path.equals("/api/ofertas") || path.equals("/api/ofertas/{id}") || path.equals("/api/sedes"))
                && method == PathItem.HttpMethod.GET;
    }
}
