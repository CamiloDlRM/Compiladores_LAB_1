%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_IDS 1000
#define MAX_ID_LEN 256

typedef struct {
    char nombre[MAX_ID_LEN];
    int numero;
} Identificador;

Identificador tabla_ids[MAX_IDS];
int num_ids = 0;
int errores = 0;
FILE *salida;

int buscar_o_agregar_id(const char *nombre) {
    for (int i = 0; i < num_ids; i++) {
        if (strcmp(tabla_ids[i].nombre, nombre) == 0) {
            return tabla_ids[i].numero;
        }
    }
    if (num_ids < MAX_IDS) {
        strcpy(tabla_ids[num_ids].nombre, nombre);
        tabla_ids[num_ids].numero = num_ids + 1;
        return tabla_ids[num_ids++].numero;
    }
    return -1;
}

void imprimir_token(const char *tipo, const char *valor) {
    fprintf(salida, "%s=%s ", tipo, valor);
}

void imprimir_palabra_reservada(const char *palabra) {
    fprintf(salida, "%s ", palabra);
}

void imprimir_id(const char *nombre) {
    int num = buscar_o_agregar_id(nombre);
    fprintf(salida, "id%d=%s ", num, nombre);
}

void imprimir_error(const char *token) {
    fprintf(salida, "ERROR= %s ", token);
    errores++;
}

void imprimir_resumen() {
    fprintf(salida, "\n%d Identificadores\n", num_ids);
    for (int i = 0; i < num_ids; i++) {
        fprintf(salida, "Id%d=%s\n", tabla_ids[i].numero, tabla_ids[i].nombre);
    }
    fprintf(salida, "\n%d Errores\n", errores);
}

%}

%option noyywrap
%option yylineno

DIGITO          [0-9]
LETRA           [a-zA-Z]
ENTERO_POS      {DIGITO}+
ENTERO          [+-]?{DIGITO}+
LONG            {ENTERO}[lL]
DECIMAL         ({DIGITO}+\.{DIGITO}*|{DIGITO}*\.{DIGITO}+|{DIGITO}+[eE][+-]?{DIGITO}+|({DIGITO}+\.{DIGITO}*|{DIGITO}*\.{DIGITO}+)[eE][+-]?{DIGITO}+)
IMAGINARIO      ({ENTERO}|{DECIMAL})[jJ]
ID              ({LETRA}|_)({LETRA}|{DIGITO}|_)*
STRING          (\"[^\"\n]*\"|'[^'\n]*')
COMENTARIO      #[^\n]*

%%

{COMENTARIO}    { }

"and"           { imprimir_palabra_reservada("AND"); }
"or"            { imprimir_palabra_reservada("OR"); }
"not"           { imprimir_palabra_reservada("NOT"); }
"is"            { imprimir_palabra_reservada("IS"); }
"in"            { imprimir_palabra_reservada("in"); }
"if"            { imprimir_palabra_reservada("IF"); }
"elif"          { imprimir_palabra_reservada("ELIF"); }
"else"          { imprimir_palabra_reservada("ELSE"); }
"while"         { imprimir_palabra_reservada("WHILE"); }
"for"           { imprimir_palabra_reservada("FOR"); }
"def"           { imprimir_palabra_reservada("DEF"); }
"return"        { imprimir_palabra_reservada("RETURN"); }
"break"         { imprimir_palabra_reservada("BREAK"); }
"continue"      { imprimir_palabra_reservada("CONTINUE"); }
"pass"          { imprimir_palabra_reservada("PASS"); }
"print"         { imprimir_palabra_reservada("PRINT"); }
"import"        { imprimir_palabra_reservada("IMPORT"); }
"True"          { imprimir_palabra_reservada("TRUE"); }
"False"         { imprimir_palabra_reservada("FALSE"); }
"range"         { imprimir_palabra_reservada("RANGE"); }

"**="           { imprimir_token("asig_pot", yytext); }
"//="           { imprimir_token("asig_divEntera", yytext); }
">>="           { imprimir_token("asig_desplDer", yytext); }
"<<="           { imprimir_token("asig_desplIzq", yytext); }
"+="            { imprimir_token("asig_suma", yytext); }
"-="            { imprimir_token("asig_menos", yytext); }
"*="            { imprimir_token("asig_mult", yytext); }
"/="            { imprimir_token("asig_div", yytext); }
"%="            { imprimir_token("asig_mod", yytext); }
"&="            { imprimir_token("asig_bitAnd", yytext); }
"|="            { imprimir_token("asig_bitOr", yytext); }
"^="            { imprimir_token("asig_bitXor", yytext); }

"**"            { imprimir_token("pot", yytext); }
"//"            { imprimir_token("divEntera", yytext); }
"<<"            { imprimir_token("desplIzq", yytext); }
">>"            { imprimir_token("desplDer", yytext); }
"<="            { imprimir_token("menor_ig", yytext); }
">="            { imprimir_token("mayor_ig", yytext); }
"=="            { imprimir_token("comp", yytext); }
"!="            { imprimir_token("diff", yytext); }
"<>"            { imprimir_token("diff", yytext); }

"=?"            { imprimir_error("=?"); }

"+"             { imprimir_token("suma", yytext); }
"-"             { imprimir_token("menos", yytext); }
"*"             { imprimir_token("mult", yytext); }
"/"             { imprimir_token("div", yytext); }
"%"             { imprimir_token("mod", yytext); }
"&"             { imprimir_token("bitAnd", yytext); }
"|"             { imprimir_token("bitOr", yytext); }
"^"             { imprimir_token("bitXor", yytext); }
"~"             { imprimir_token("bitNot", yytext); }
"<"             { imprimir_token("menor", yytext); }
">"             { imprimir_token("mayor", yytext); }

"("             { imprimir_token("parabre", yytext); }
")"             { imprimir_token("parcierr", yytext); }
"["             { imprimir_token("corabre", yytext); }
"]"             { imprimir_token("corcierr", yytext); }
"="             { fprintf(salida, "asig= = "); }
";"             { imprimir_token("puntoycoma", yytext); }
","             { imprimir_token("coma", yytext); }
":"             { imprimir_token("dospunt", yytext); }
"."             { imprimir_token("punto", yytext); }

{IMAGINARIO}    { imprimir_token("imaginario", yytext); }
{DECIMAL}       { imprimir_token("real", yytext); }
{LONG}          { imprimir_token("long", yytext); }
{DIGITO}+{LETRA}+   { imprimir_error(yytext); }
"+"?{ENTERO_POS}    { imprimir_token("entero", yytext); }
"-"{ENTERO_POS}     { imprimir_token("entero", yytext); }
{STRING}        { imprimir_token("cadena", yytext); }
{ID}            { imprimir_id(yytext); }

[ \t]+          { }
\r?\n           { fprintf(salida, "\n"); }
\r              { }
.               { imprimir_error(yytext); }

%%

int main(int argc, char *argv[]) {
    if (argc != 3) {
        fprintf(stderr, "Uso: %s <archivo_entrada.py> <archivo_salida.txt>\n", argv[0]);
        return 1;
    }

    FILE *entrada = fopen(argv[1], "r");
    if (!entrada) {
        fprintf(stderr, "Error: No se pudo abrir '%s'\n", argv[1]);
        return 1;
    }

    salida = fopen(argv[2], "w");
    if (!salida) {
        fprintf(stderr, "Error: No se pudo crear '%s'\n", argv[2]);
        fclose(entrada);
        return 1;
    }

    yyin = entrada;
    yylex();
    imprimir_resumen();

    fclose(entrada);
    fclose(salida);

    printf("✅ Análisis completado\n");
    printf("   Identificadores: %d\n", num_ids);
    printf("   Errores: %d\n", errores);

    return 0;
}