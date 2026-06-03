%{
/*
 * TaskLang++ Parser
 * Parses TaskLang++ programs and outputs execution summary
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Forward declarations */
void yyerror(const char *s);
int yylex(void);
extern int line_num;

/* Circular dependency detection - simple adjacency list */
#define MAX_TASKS 100
char *task_names[MAX_TASKS];
char *task_deps[MAX_TASKS];
int task_count = 0;

void register_task(const char *name) {
    task_names[task_count] = strdup(name);
    task_deps[task_count] = NULL;
    task_count++;
}

void register_dependency(const char *task, const char *dep) {
    for (int i = 0; i < task_count; i++) {
        if (strcmp(task_names[i], task) == 0) {
            task_deps[i] = strdup(dep);
            break;
        }
    }
}

/* Simple circular dependency check (A->B->A) */
void check_circular() {
    for (int i = 0; i < task_count; i++) {
        if (task_deps[i] != NULL) {
            for (int j = 0; j < task_count; j++) {
                if (task_deps[j] != NULL &&
                    strcmp(task_names[i], task_deps[j]) == 0 &&
                    strcmp(task_names[j], task_deps[i]) == 0) {
                    fprintf(stderr, "WARNING: Circular dependency detected between '%s' and '%s'!\n",
                            task_names[i], task_names[j]);
                }
            }
        }
    }
}

/* Current task being parsed */
char *current_task = NULL;
char *current_script = NULL;
char *current_schedule = NULL;
char *current_dep = NULL;
char *current_condition = NULL;
int parse_errors = 0;
%}

/* Token types */
%union {
    char *str;
    int   num;
}

/* Tokens */
%token TASK RUN EVERY DAY WEEK AT ON AFTER BEFORE IF DEPENDS RETRY TIMES NOTIFY
%token SUCCESS FAILURE LBRACE RBRACE
%token <str> ID STRING TIME DAYNAME
%token <num> NUMBER

/* Non-terminal types */
%type <str> schedule_stmt condition_stmt dep_stmt

%%

/* ─── Top-level program ─── */
program
    : task_list
        {
            check_circular();
            printf("\n--- EXECUTION COMPLETE ---\n");
        }
    ;

task_list
    : task_list task_def
    | task_def
    ;

/* ─── Task definition ─── */
task_def
    : TASK ID LBRACE
        {
            current_task      = strdup($2);
            current_script    = NULL;
            current_schedule  = NULL;
            current_dep       = NULL;
            current_condition = NULL;
            register_task($2);
        }
      stmt_list RBRACE
        {
            printf("Executing Task: %s\n", current_task);
            if (current_script)   printf("  Script: %s\n",     current_script);
            /* Always print Schedule line — empty if no schedule (matches expected output) */
            printf("  Schedule: %s\n", current_schedule ? current_schedule : "");
            if (current_dep)      printf("  Depends on: %s\n", current_dep);
            if (current_condition)printf("  Condition: %s\n",  current_condition);
            printf("\n");

            free(current_task);
            if (current_script)    free(current_script);
            if (current_schedule)  free(current_schedule);
            if (current_dep)       free(current_dep);
            if (current_condition) free(current_condition);
        }
    ;

/* ─── Statement list inside a task ─── */
stmt_list
    : stmt_list stmt
    | stmt
    ;

stmt
    : run_stmt
    | schedule_stmt   { current_schedule  = $1; }
    | dep_stmt        { 
                        current_dep = $1; 
                        register_dependency(current_task, $1);
                      }
    | condition_stmt  { current_condition = $1; }
    | retry_stmt
    | notify_stmt
    ;

/* ─── RUN statement ─── */
run_stmt
    : RUN STRING      { current_script = strdup($2); }
    ;

/* ─── SCHEDULE statements ─── */
schedule_stmt
    : EVERY DAY AT TIME
        {
            char buf[64];
            snprintf(buf, sizeof(buf), "EVERY DAY AT %s", $4);
            $$ = strdup(buf);
        }
    | EVERY WEEK ON DAYNAME AT TIME
        {
            char buf[64];
            snprintf(buf, sizeof(buf), "EVERY WEEK ON %s AT %s", $4, $6);
            $$ = strdup(buf);
        }
    | AT TIME
        {
            char buf[32];
            snprintf(buf, sizeof(buf), "AT %s", $2);
            $$ = strdup(buf);
        }
    ;

/* ─── DEPENDENCY statements ─── */
dep_stmt
    : AFTER ID
        {
            char buf[128];
            snprintf(buf, sizeof(buf), "%s", $2);
            $$ = strdup(buf);
        }
    | BEFORE ID
        {
            char buf[128];
            snprintf(buf, sizeof(buf), "%s (before)", $2);
            $$ = strdup(buf);
        }
    | DEPENDS ON ID
        {
            char buf[128];
            snprintf(buf, sizeof(buf), "%s", $3);
            $$ = strdup(buf);
        }
    ;

/* ─── CONDITION statement ─── */
condition_stmt
    : IF SUCCESS    { $$ = strdup("success"); }
    | IF FAILURE    { $$ = strdup("failure"); }
    | IF ID         { $$ = strdup($2); }
    ;

/* ─── RETRY statement ─── */
retry_stmt
    : RETRY NUMBER TIMES
        {
            printf("  [Config] Retry up to %d times\n", $2);
        }
    ;

/* ─── NOTIFY statement ─── */
notify_stmt
    : NOTIFY STRING
        {
            printf("  [Config] Notify: %s\n", $2);
        }
    ;

%%

/* ─── Error handler ─── */
void yyerror(const char *s) {
    fprintf(stderr, "Syntax Error at line %d: %s\n", line_num, s);
    parse_errors++;
}

/* ─── Main entry point ─── */
int main(void) {
    printf("Parsing TaskLang++ input...\n\n");
    printf("--- EXECUTION START ---\n\n");
    int result = yyparse();
    if (parse_errors > 0) {
        fprintf(stderr, "\nParsing FAILED with %d error(s).\n", parse_errors);
        return 1;
    }
    return result;
}
