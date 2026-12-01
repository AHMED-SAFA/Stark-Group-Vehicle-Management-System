package com.starkgroup.vms;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.starkgroup.vms.dto.request.AssignDriverRequest;
import com.starkgroup.vms.dto.request.DriverRequest;
import com.starkgroup.vms.dto.request.LoginRequest;
import com.starkgroup.vms.dto.request.MaintenanceRequest;
import com.starkgroup.vms.dto.request.VehicleRequest;
import com.starkgroup.vms.dto.request.VehicleStatusUpdateRequest;
import com.starkgroup.vms.enums.DriverStatus;
import com.starkgroup.vms.enums.MaintenanceType;
import com.starkgroup.vms.enums.VehicleStatus;
import com.starkgroup.vms.enums.VehicleType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;

import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = {
        "ADMIN_USERNAME=test-admin",
        "ADMIN_PASSWORD=test-admin-password"
})
@AutoConfigureMockMvc
class Assignment2IntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    private String jwtToken;

    @BeforeEach
    void obtainAuthToken() throws Exception {
        LoginRequest loginRequest = new LoginRequest("test-admin", "test-admin-password");
        MvcResult result = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginRequest)))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        jwtToken = "Bearer " + root.path("data").path("token").asText();
    }

    @Test
    @DisplayName("Full Assignment 2 fleet workflow: drivers, assignment, status, documents, maintenance, filtering, dashboard")
    void fullFleetWorkflow() throws Exception {
        // 1. Create a driver
        DriverRequest driverRequest = DriverRequest.builder()
                .fullName("Phil Coulson")
                .licenseNumber("DL-A2-9001")
                .phone("+1-555-9001")
                .email("coulson@starkgroup.com")
                .licenseExpiryDate(LocalDate.now().plusYears(2))
                .address("Shield HQ")
                .status(DriverStatus.ACTIVE)
                .build();

        MvcResult driverResult = mockMvc.perform(post("/api/drivers")
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(driverRequest)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.fullName", is("Phil Coulson")))
                .andExpect(jsonPath("$.data.licenseNumber", is("DL-A2-9001")))
                .andReturn();

        Long driverId = objectMapper.readTree(driverResult.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        // Duplicate license should return 409
        mockMvc.perform(post("/api/drivers")
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(driverRequest)))
                .andExpect(status().isConflict());

        // 2. Create a vehicle in MAINTENANCE status
        VehicleRequest vehicleRequest = VehicleRequest.builder()
                .vehicleNumber("SG-A2-100")
                .brand("Mercedes-Benz")
                .model("G-Class")
                .type(VehicleType.SUV)
                .color("Obsidian Black")
                .year(2024)
                .ownerName("Stark Fleet")
                .status(VehicleStatus.MAINTENANCE)
                .registrationDate(LocalDate.of(2024, 1, 15))
                .build();

        MvcResult vehicleResult = mockMvc.perform(post("/api/vehicles")
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(vehicleRequest)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.status", is("MAINTENANCE")))
                .andReturn();

        Long vehicleId = objectMapper.readTree(vehicleResult.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        // 3. Assign driver to vehicle
        mockMvc.perform(patch("/api/vehicles/{id}/assign-driver", vehicleId)
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new AssignDriverRequest(driverId))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.driverId", is(driverId.intValue())))
                .andExpect(jsonPath("$.data.driverName", is("Phil Coulson")));

        // 4. Update vehicle status to ACTIVE via PATCH
        mockMvc.perform(patch("/api/vehicles/{id}/status", vehicleId)
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new VehicleStatusUpdateRequest(VehicleStatus.ACTIVE))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status", is("ACTIVE")));

        // 5. Upload documents (one EXPIRED, one EXPIRING_SOON)
        MockMultipartFile expiredFile = new MockMultipartFile(
                "file", "tax_token.pdf", "application/pdf",
                "PDF-TAX-CONTENT".getBytes(StandardCharsets.UTF_8));

        MvcResult docResult = mockMvc.perform(multipart("/api/vehicles/{id}/documents", vehicleId)
                        .file(expiredFile)
                        .param("documentType", "TAX_TOKEN")
                        .param("documentNumber", "TAX-2024-01")
                        .param("title", "Annual Tax Token")
                        .param("issueDate", LocalDate.now().minusYears(1).toString())
                        .param("expiryDate", LocalDate.now().minusDays(5).toString())
                        .header("Authorization", jwtToken))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.expiryStatus", is("EXPIRED")))
                .andExpect(jsonPath("$.data.fileName", is("tax_token.pdf")))
                .andReturn();

        Long docId = objectMapper.readTree(docResult.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        MockMultipartFile soonFile = new MockMultipartFile(
                "file", "insurance.pdf", "application/pdf",
                "PDF-INS-CONTENT".getBytes(StandardCharsets.UTF_8));

        mockMvc.perform(multipart("/api/vehicles/{id}/documents", vehicleId)
                        .file(soonFile)
                        .param("documentType", "INSURANCE")
                        .param("expiryDate", LocalDate.now().plusDays(10).toString())
                        .header("Authorization", jwtToken))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.expiryStatus", is("EXPIRING_SOON")));

        // Download document
        mockMvc.perform(get("/api/documents/{docId}/download", docId)
                        .header("Authorization", jwtToken))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", "attachment; filename=\"tax_token.pdf\""))
                .andExpect(content().string("PDF-TAX-CONTENT"));

        // 6. Add & list maintenance records
        MaintenanceRequest maintenanceRequest = MaintenanceRequest.builder()
                .maintenanceDate(LocalDate.now())
                .maintenanceType(MaintenanceType.OIL_CHANGE)
                .cost(new BigDecimal("175.50"))
                .workshopVendor("Stark Auto Works")
                .odometerReading(12500)
                .notes("Synthetic oil + filter")
                .build();

        MvcResult maintResult = mockMvc.perform(post("/api/vehicles/{id}/maintenance", vehicleId)
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(maintenanceRequest)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.cost", is(175.50)))
                .andReturn();

        Long maintId = objectMapper.readTree(maintResult.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        mockMvc.perform(get("/api/vehicles/{id}/maintenance", vehicleId)
                        .header("Authorization", jwtToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].workshopVendor", is("Stark Auto Works")));

        // Update maintenance record
        maintenanceRequest.setCost(new BigDecimal("200.00"));
        mockMvc.perform(put("/api/maintenance/{id}", maintId)
                        .header("Authorization", jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(maintenanceRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.cost", is(200.00)));

        // 7. Server-side search, filter, sort, pagination on GET /api/vehicles
        mockMvc.perform(get("/api/vehicles")
                        .header("Authorization", jwtToken)
                        .param("query", "SG-A2-100")
                        .param("status", "ACTIVE")
                        .param("type", "SUV")
                        .param("sortBy", "vehicleNumber")
                        .param("sortDir", "asc")
                        .param("page", "0")
                        .param("size", "5"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content", hasSize(1)))
                .andExpect(jsonPath("$.data.content[0].vehicleNumber", is("SG-A2-100")))
                .andExpect(jsonPath("$.data.content[0].expiredDocumentsCount", is(1)))
                .andExpect(jsonPath("$.data.content[0].expiringSoonDocumentsCount", is(1)))
                .andExpect(jsonPath("$.data.content[0].maintenanceCount", is(1)));

        // 8. Dashboard summary
        mockMvc.perform(get("/api/dashboard/summary")
                        .header("Authorization", jwtToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalVehicles", greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.totalDrivers", greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.expiredDocuments", greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.expiringSoonDocuments", greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.totalMaintenanceRecords", greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.totalMaintenanceCost", notNullValue()));

        // 9. Delete driver should unassign cleanly
        mockMvc.perform(delete("/api/drivers/{id}", driverId)
                        .header("Authorization", jwtToken))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/vehicles/{id}", vehicleId)
                        .header("Authorization", jwtToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.driverId").doesNotExist());
    }
}
