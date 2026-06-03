# Test 5: Circular dependency (A depends on B, B depends on A)
# Parser should WARN about this!
TASK taskA {
    RUN "scriptA.sh"
    AFTER taskB
}

TASK taskB {
    RUN "scriptB.sh"
    AFTER taskA
}
