# Test 7: INVALID - unknown token (@@@), should give lexical error
TASK badTask {
    RUN "script.sh"
    @@@ invalid_token
    EVERY DAY AT 08:00
}
