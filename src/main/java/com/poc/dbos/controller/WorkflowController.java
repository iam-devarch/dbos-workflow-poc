package com.poc.dbos.controller;

import com.poc.dbos.workflow.ApprovalTopic;
import com.poc.dbos.workflow.OrderWorkflows;
import dev.dbos.transact.DBOS;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Duration;
import java.util.*;

@RestController
@RequestMapping("/api")
public class WorkflowController {

    private static final Logger log = LoggerFactory.getLogger(WorkflowController.class);

    private final OrderWorkflows orderWorkflows;
    private final DBOS dbos;

    public WorkflowController(OrderWorkflows orderWorkflows, DBOS dbos) {
        this.orderWorkflows = orderWorkflows;
        this.dbos = dbos;
    }

    // -------------------------------------------------------------------------
    // Trigger individual workflows
    // -------------------------------------------------------------------------

    @PostMapping("/orders")
    public ResponseEntity<Map<String, String>> triggerOrder(
            @RequestParam(required = false) String orderId) {
        String id = id("ORD", orderId);
        var handle = dbos.startWorkflow(() -> orderWorkflows.processOrder(id));
        return accepted(handle.workflowId(), "ORDER");
    }

    @PostMapping("/loans")
    public ResponseEntity<Map<String, String>> triggerLoan(
            @RequestParam(required = false) String loanId) {
        String id = id("LOAN", loanId);
        var handle = dbos.startWorkflow(() -> orderWorkflows.loanApprovalWorkflow(id));
        return accepted(handle.workflowId(), "LOAN_APPROVAL");
    }

    @PostMapping("/mortgages")
    public ResponseEntity<Map<String, String>> triggerMortgage(
            @RequestParam(required = false) String mortgageId) {
        String id = id("MORT", mortgageId);
        var handle = dbos.startWorkflow(() -> orderWorkflows.mortgageApprovalWorkflow(id));
        return accepted(handle.workflowId(), "MORTGAGE_APPROVAL");
    }

    // -------------------------------------------------------------------------
    // Approval endpoints
    // -------------------------------------------------------------------------

    @PostMapping("/approve/{workflowId}/stage1")
    public ResponseEntity<Map<String, String>> approveStage1(
            @PathVariable String workflowId,
            @RequestParam(defaultValue = "APPROVED") String decision) {
        dbos.send(workflowId, decision, ApprovalTopic.APPROVAL, null);
        log.info("Sent stage-1 decision [{}] to workflow [{}]", decision, workflowId);
        return ResponseEntity.ok(Map.of("workflowId", workflowId, "stage", "1", "decision", decision));
    }

    @PostMapping("/approve/{workflowId}/stage2")
    public ResponseEntity<Map<String, String>> approveStage2(
            @PathVariable String workflowId,
            @RequestParam(defaultValue = "APPROVED") String decision) {
        dbos.send(workflowId, decision, ApprovalTopic.APPROVAL, null);
        log.info("Sent stage-2 decision [{}] to workflow [{}]", decision, workflowId);
        return ResponseEntity.ok(Map.of("workflowId", workflowId, "stage", "2", "decision", decision));
    }

    // -------------------------------------------------------------------------
    // Status
    // -------------------------------------------------------------------------

    @GetMapping("/status/{workflowId}")
    public ResponseEntity<Map<String, Object>> status(@PathVariable String workflowId) {
        var handle = dbos.retrieveWorkflow(workflowId);
        var workflowStatus = handle.getStatus();

        Map<String, Object> response = new LinkedHashMap<>();
        response.put("workflowId", workflowId);

        if (workflowStatus == null) {
            response.put("status", "NOT_FOUND");
            return ResponseEntity.ok(response);
        }

        response.put("status", workflowStatus.status());
        response.put("name", workflowStatus.workflowName());
        response.put("createdAt", workflowStatus.createdAt());
        response.put("updatedAt", workflowStatus.updatedAt());

        // Also include the event-based business status if set (approval gates / completion)
        Object eventStatus = dbos.getEvent(workflowId, "status", Duration.ofMillis(500)).orElse(null);
        if (eventStatus != null) {
            response.put("businessStatus", eventStatus);
        }

        return ResponseEntity.ok(response);
    }

    // -------------------------------------------------------------------------
    // Load test
    // -------------------------------------------------------------------------

    @PostMapping("/loadtest")
    public ResponseEntity<Map<String, Object>> loadTest(
            @RequestParam(defaultValue = "5") int orders,
            @RequestParam(defaultValue = "5") int loans,
            @RequestParam(defaultValue = "5") int mortgages) {

        List<String> launched = new ArrayList<>();

        for (int i = 1; i <= orders; i++) {
            String id = "ORD-LOAD-" + i + "-" + shortUuid();
            launched.add(dbos.startWorkflow(() -> orderWorkflows.processOrder(id)).workflowId());
        }
        for (int i = 1; i <= loans; i++) {
            String id = "LOAN-LOAD-" + i + "-" + shortUuid();
            launched.add(dbos.startWorkflow(() -> orderWorkflows.loanApprovalWorkflow(id)).workflowId());
        }
        for (int i = 1; i <= mortgages; i++) {
            String id = "MORT-LOAD-" + i + "-" + shortUuid();
            launched.add(dbos.startWorkflow(() -> orderWorkflows.mortgageApprovalWorkflow(id)).workflowId());
        }

        log.info("Load test launched: {} orders, {} loans, {} mortgages", orders, loans, mortgages);
        return ResponseEntity.accepted().body(Map.of(
                "launched", launched.size(),
                "workflowIds", launched
        ));
    }

    // -------------------------------------------------------------------------
    // Health
    // -------------------------------------------------------------------------

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "UP"));
    }

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    private String id(String prefix, String provided) {
        return provided != null ? provided : prefix + "-" + shortUuid();
    }

    private String shortUuid() {
        return UUID.randomUUID().toString().substring(0, 8).toUpperCase();
    }

    private ResponseEntity<Map<String, String>> accepted(String workflowId, String type) {
        return ResponseEntity.accepted().body(Map.of(
                "workflowId", workflowId,
                "type", type,
                "status", "STARTED"
        ));
    }
}