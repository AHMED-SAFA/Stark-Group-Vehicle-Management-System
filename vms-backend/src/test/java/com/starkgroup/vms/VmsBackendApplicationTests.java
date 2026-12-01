package com.starkgroup.vms;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(properties = {
        "ADMIN_USERNAME=test-admin",
        "ADMIN_PASSWORD=test-admin-password"
})
class VmsBackendApplicationTests {

    @Test
    void contextLoads() {
    }
}
