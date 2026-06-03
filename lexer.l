%{
/* 
 * TaskLang++ Lexer
 * Tokenizes TaskLang++ source programs
 */
#include "parser.tab.h"
#include <stdio.h>
#include <string.h>

int line_num = 1;
%}

%option noyywrap
/* stops flex from asking "is there more input?"
removes need for defining wrapper function */

/* Patterns-regex definitions */
DIGIT       [0-9]
LETTER      [a-zA-Z]
ID          [a-zA-Z][a-zA-Z0-9_]*
TIME        {DIGIT}{DIGIT}:{DIGIT}{DIGIT}
STRING      \"[^\"]*\"
WHITESPACE  [ \t\r]+

%%

"TASK"          { return TASK; }
"RUN"           { return RUN; }
"EVERY"         { return EVERY; }
"DAY"           { return DAY; }
"WEEK"          { return WEEK; }
"AT"            { return AT; }
"ON"            { return ON; }
"AFTER"         { return AFTER; }
"BEFORE"        { return BEFORE; }
"IF"            { return IF; }
"DEPENDS"       { return DEPENDS; }
"RETRY"         { return RETRY; }
"TIMES"         { return TIMES; }
"NOTIFY"        { return NOTIFY; }
"success"       { return SUCCESS; }
"failure"       { return FAILURE; }
"MONDAY"        { yylval.str = strdup(yytext); return DAYNAME; }
"TUESDAY"       { yylval.str = strdup(yytext); return DAYNAME; }
"WEDNESDAY"     { yylval.str = strdup(yytext); return DAYNAME; }
"THURSDAY"      { yylval.str = strdup(yytext); return DAYNAME; }
"FRIDAY"        { yylval.str = strdup(yytext); return DAYNAME; }
"SATURDAY"      { yylval.str = strdup(yytext); return DAYNAME; }
"SUNDAY"        { yylval.str = strdup(yytext); return DAYNAME; }

{TIME}          { yylval.str = strdup(yytext); return TIME; }
{STRING}        { yylval.str = strdup(yytext); return STRING; }
{DIGIT}+        { yylval.num = atoi(yytext); return NUMBER; }
{ID}            { yylval.str = strdup(yytext); return ID; }

"{"             { return LBRACE; }
"}"             { return RBRACE; }

{WHITESPACE}    { /* skip whitespace */ }
"\n"            { line_num++; }
"#"[^\n]*       { /* skip comments */ }

.               { 
                    fprintf(stderr, "Lexical Error at line %d: Unknown character '%s'\n", line_num, yytext); 
                    /*catching invalid characters */
                }

%%
