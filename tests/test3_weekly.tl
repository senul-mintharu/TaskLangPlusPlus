# Test 3: Weekly task on specific day
TASK weeklyBackup {
    RUN "full_backup.sh"
    EVERY WEEK ON SATURDAY AT 23:00
}

TASK mondayReport {
    RUN "weekly_report.py"
    EVERY WEEK ON MONDAY AT 08:00
}
