# Test 4: Task with retry and notification
TASK deployApp {
    RUN "deploy.sh"
    EVERY DAY AT 09:00
    RETRY 3 TIMES
    NOTIFY "admin@company.com"
}

TASK healthCheck {
    RUN "health.sh"
    AFTER deployApp
    IF success
    RETRY 5 TIMES
}
