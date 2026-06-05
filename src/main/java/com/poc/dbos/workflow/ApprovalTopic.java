package com.poc.dbos.workflow;

import java.time.Duration;

public class ApprovalTopic {
    // Use ONE topic for all approvals — DBOS queues them FIFO per workflow
    public static final String APPROVAL  = "approval";
    public static final Duration APPROVAL_TIMEOUT = Duration.ofMinutes(120);
}
