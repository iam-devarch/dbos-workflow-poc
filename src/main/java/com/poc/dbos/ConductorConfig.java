package com.poc.dbos;

import dev.dbos.transact.spring.DBOSConfigCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class ConductorConfig {

    @Bean
    public DBOSConfigCustomizer conductorCustomizer() {
        return config -> {
            String key = System.getenv("DBOS_CONDUCTOR_KEY");
            System.out.println(">>> DBOS_CONDUCTOR_KEY present: " + (key != null && !key.isBlank()));
            if (key != null && !key.isBlank()) {
                return config.withConductorKey(key);
            }
            return config;
        };
    }
}
