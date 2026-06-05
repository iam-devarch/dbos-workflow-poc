package com.poc.dbos.workflow;

import dev.dbos.transact.DBOS;
import dev.dbos.transact.workflow.Workflow;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.concurrent.ThreadLocalRandom;

@Service
public class OrderWorkflowsImpl implements OrderWorkflows {

    private static final Logger log = LoggerFactory.getLogger(OrderWorkflowsImpl.class);

    private final DBOS dbos;

    public OrderWorkflowsImpl(DBOS dbos) {
        this.dbos = dbos;
    }

    // -------------------------------------------------------------------------
    // Shared simulation utility
    // -------------------------------------------------------------------------

    /**
     * Simulates real work by sleeping a random duration between minMinutes and maxMinutes.
     * Must always be called inside a runStep lambda.
     */
    private void simulateWork(String label, int minMinutes, int maxMinutes) {
        long seconds = ThreadLocalRandom.current().nextLong(minMinutes * 60L, maxMinutes * 60L);
        log.info("  [{}] simulating {}–{} min work (actual: {}s)", label, minMinutes, maxMinutes, seconds);
        try { Thread.sleep(Duration.ofSeconds(seconds)); } catch (InterruptedException ignored) {}
    }

    // -------------------------------------------------------------------------
    // Workflow 1: Simple Order Processing (no approval, short sleep for crash demo)
    // -------------------------------------------------------------------------

    private void validatePayment(String id) {
        log.info("[{}] Step 1/4 - Payment validated", id);
    }

    private void reserveInventory(String id) {
        log.info("[{}] Step 2/4 - Inventory reserved", id);
        try { Thread.sleep(500); } catch (InterruptedException ignored) {}
    }

    private void notifyWarehouse(String id) {
        log.info("[{}] Step 3/4 - Warehouse notified", id);
    }

    private void sendConfirmation(String id) {
        log.info("[{}] Step 4/4 - Confirmation sent", id);
    }

    @Override
    @Workflow
    public void processOrder(String orderId) {
        log.info("[{}] ORDER workflow started", orderId);
        dbos.runStep(() -> validatePayment(orderId),  "validatePayment");
        dbos.runStep(() -> reserveInventory(orderId), "reserveInventory");
        // 10s durable sleep — kill app here to demo crash recovery
        log.info("[{}] Sleeping 10s — kill the app NOW to demo crash recovery!", orderId);
        dbos.sleep(Duration.ofSeconds(10));
        dbos.runStep(() -> notifyWarehouse(orderId),  "notifyWarehouse");
        dbos.runStep(() -> sendConfirmation(orderId), "sendConfirmation");
        log.info("[{}] ORDER workflow COMPLETE", orderId);
    }

    // -------------------------------------------------------------------------
    // Workflow 2: Loan Approval — 1 human approval gate
    // -------------------------------------------------------------------------

    @Override
    @Workflow
    public void loanApprovalWorkflow(String loanId) {
        log.info("[{}] LOAN workflow started", loanId);

        dbos.runStep(() -> {
            log.info("[{}] Step 1/3 - Validating loan application", loanId);
            simulateWork(loanId, 0, 1);
        }, "validateApplication");

        dbos.runStep(() -> {
            log.info("[{}] Step 2/3 - Running credit check", loanId);
            simulateWork(loanId, 0, 1);
        }, "creditCheck");

        dbos.setEvent("status", "AWAITING_APPROVAL_1");
        log.info("[{}] *** PAUSED — waiting for Manager approval (topic: {}) ***",
                loanId, ApprovalTopic.APPROVAL);

        String decision = (String) dbos.recv(ApprovalTopic.APPROVAL, ApprovalTopic.APPROVAL_TIMEOUT)
                .orElse(null);

        if (!"APPROVED".equalsIgnoreCase(decision)) {
            log.warn("[{}] LOAN REJECTED or timed out. Decision: {}", loanId, decision);
            dbos.setEvent("status", "REJECTED");
            return;
        }

        log.info("[{}] Approval 1 GRANTED — continuing", loanId);
        dbos.setEvent("status", "APPROVED_DISBURSING");

        dbos.runStep(() -> {
            log.info("[{}] Step 3/3 - Disbursing funds", loanId);
            simulateWork(loanId, 0, 1);
        }, "disburseFunds");

        dbos.runStep(() -> log.info("[{}] Step final - Applicant notified", loanId), "notifyApplicant");

        dbos.setEvent("status", "COMPLETE");
        log.info("[{}] LOAN workflow COMPLETE", loanId);
    }

    // -------------------------------------------------------------------------
    // Workflow 3: Mortgage Approval — 2 sequential human approval gates
    //
    // -------------------------------------------------------------------------

    @Override
    @Workflow
    public void mortgageApprovalWorkflow(String mortgageId) {
        log.info("[{}] MORTGAGE workflow started", mortgageId);

        dbos.runStep(() -> {
            log.info("[{}] Step 1/4 - Verifying documents", mortgageId);
            simulateWork(mortgageId, 0, 1);
        }, "documentVerification");

        dbos.runStep(() -> {
            log.info("[{}] Step 2/4 - Property valuation", mortgageId);
            simulateWork(mortgageId, 0, 1);
        }, "propertyValuation");

        dbos.setEvent("status", "AWAITING_UNDERWRITER");
        log.info("[{}] *** Blocking on RECV stage-1 ***", mortgageId);

        String underwriterDecision = (String) dbos.recv(ApprovalTopic.APPROVAL, ApprovalTopic.APPROVAL_TIMEOUT)
                .orElse(null);
        log.info("[{}] RECV stage-1 returned: [{}]", mortgageId, underwriterDecision);

        if (!"APPROVED".equalsIgnoreCase(underwriterDecision)) {
            log.warn("[{}] REJECTED at underwriter. Decision: {}", mortgageId, underwriterDecision);
            dbos.setEvent("status", "REJECTED_UNDERWRITER");
            return;
        }

        dbos.runStep(() -> {
            log.info("[{}] Step 3/4 - Risk assessment", mortgageId);
            simulateWork(mortgageId, 0, 1);
        }, "riskAssessment");

        dbos.setEvent("status", "AWAITING_SENIOR_CREDIT_OFFICER");
        log.info("[{}] *** Blocking on RECV stage-2 ***", mortgageId);

        String seniorDecision = (String) dbos.recv(ApprovalTopic.APPROVAL, ApprovalTopic.APPROVAL_TIMEOUT)
                .orElse(null);
        log.info("[{}] RECV stage-2 returned: [{}]", mortgageId, seniorDecision);

        if (!"APPROVED".equalsIgnoreCase(seniorDecision)) {
            log.warn("[{}] REJECTED at senior stage. Decision: {}", mortgageId, seniorDecision);
            dbos.setEvent("status", "REJECTED_SENIOR");
            return;
        }

        dbos.runStep(() -> {
            log.info("[{}] Step 4/4 - Preparing loan offer", mortgageId);
            simulateWork(mortgageId, 0, 1);
        }, "prepareLoanOffer");

        dbos.runStep(() -> log.info("[{}] Step final - Applicant notified", mortgageId), "notifyApplicant");

        dbos.setEvent("status", "COMPLETE");
        log.info("[{}] MORTGAGE workflow COMPLETE", mortgageId);
    }
}
