package com.poc.dbos.workflow;

public interface OrderWorkflows {
    void processOrder(String orderId);
    void loanApprovalWorkflow(String loanId);
    void mortgageApprovalWorkflow(String mortgageId);
}
