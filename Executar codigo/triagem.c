/* SIG-LogiTech | Terminal de Triagem e Cubagem (padrao C99) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_ENCOMENDAS 100
#define NUM_DOCAS 4
#define BAIAS_POR_DOCA 5
#define FATOR_CUBAGEM 300.0f      /* kg por metro cubico (modal rodoviario) */
#define TARIFA_POR_KG 2.75f       /* R$ por kg taxavel */
#define ARQUIVO_MANIFESTO "manifesto_triagem.txt"

typedef struct {
    int id;
    char codigoRastreio[14];      /* 13 caracteres + terminador */
    float pesoRealKg;
    float comprimentoCm, larguraCm, alturaCm;
    float pesoCubadoKg;
    float pesoTaxavelKg;
    float valorFrete;
    int doca;                     /* 1 a 4 */
    int baia;                     /* 1 a 5 */
    int expedida;                 /* 0 = no patio | 1 = embarcada */
} Encomenda;

/* Vetores globais somente leitura: nome e taxa base de cada regiao */
const char *NOMES_REGIOES[NUM_DOCAS] = {"Sudeste", "Sul", "Centro-Oeste", "Norte/Nordeste"};
const float TAXA_BASE[NUM_DOCAS] = {25.00f, 38.00f, 45.00f, 62.00f};

void limparBuffer(void);
float lerFloatPositivo(const char *mensagem);
int lerInteiroFaixa(const char *mensagem, int minimo, int maximo);
void inicializarMatriz(int matriz[NUM_DOCAS][BAIAS_POR_DOCA]);
float calcularPesoCubado(float compCm, float largCm, float altCm);
float definirPesoTaxavel(float pesoReal, float pesoCubado);
float calcularValorFrete(float pesoTaxavel, int doca);
int alocarBaia(int matriz[NUM_DOCAS][BAIAS_POR_DOCA], int doca, int id);
void cadastrarEncomenda(Encomenda lista[], int *total, int matriz[NUM_DOCAS][BAIAS_POR_DOCA]);
void exibirRelatorio(const Encomenda lista[], int total);
void exibirMapaDocas(int matriz[NUM_DOCAS][BAIAS_POR_DOCA]);
void expedirDoca(Encomenda lista[], int total, int matriz[NUM_DOCAS][BAIAS_POR_DOCA]);
int salvarManifesto(const Encomenda lista[], int total);
int carregarManifesto(Encomenda lista[], int matriz[NUM_DOCAS][BAIAS_POR_DOCA]);

int main(void) {
    Encomenda encomendas[MAX_ENCOMENDAS];
    int mapaDocas[NUM_DOCAS][BAIAS_POR_DOCA];
    int total, opcao;

    inicializarMatriz(mapaDocas);
    total = carregarManifesto(encomendas, mapaDocas);
    printf("%d encomenda(s) recuperada(s) do arquivo.\n", total);

    do {
        printf("\n===== SIG-LOGITECH | TERMINAL DE TRIAGEM =====\n");
        printf("[1] Aferir cubagem, calcular frete e alocar baia\n");
        printf("[2] Relatorio de encomendas triadas\n");
        printf("[3] Mapa de ocupacao das docas (4x5)\n");
        printf("[4] Expedir doca (liberar baias apos embarque)\n");
        printf("[5] Salvar manifesto em arquivo\n");
        printf("[0] Salvar e sair\n");
        opcao = lerInteiroFaixa("Opcao: ", 0, 5);

        switch (opcao) {
            case 1: cadastrarEncomenda(encomendas, &total, mapaDocas); break;
            case 2: exibirRelatorio(encomendas, total); break;
            case 3: exibirMapaDocas(mapaDocas); break;
            case 4: expedirDoca(encomendas, total, mapaDocas); break;
            case 5:
            case 0:
                if (salvarManifesto(encomendas, total))
                    printf("Manifesto gravado em %s.\n", ARQUIVO_MANIFESTO);
                break;
        }
    } while (opcao != 0);

    printf("Terminal encerrado.\n");
    return 0;
}

void limparBuffer(void) {
    int c;
    while ((c = getchar()) != '\n' && c != EOF) { }
}

float lerFloatPositivo(const char *mensagem) {
    float valor;
    int lido;
    do {
        printf("%s", mensagem);
        lido = scanf("%f", &valor);
        limparBuffer();
        if (lido != 1 || valor <= 0.0f)
            printf("Valor invalido. Informe um numero maior que zero.\n");
    } while (lido != 1 || valor <= 0.0f);
    return valor;
}

int lerInteiroFaixa(const char *mensagem, int minimo, int maximo) {
    int valor, lido;
    do {
        printf("%s", mensagem);
        lido = scanf("%d", &valor);
        limparBuffer();
        if (lido != 1 || valor < minimo || valor > maximo)
            printf("Valor invalido. Informe de %d a %d.\n", minimo, maximo);
    } while (lido != 1 || valor < minimo || valor > maximo);
    return valor;
}

void inicializarMatriz(int matriz[NUM_DOCAS][BAIAS_POR_DOCA]) {
    int i, j;
    for (i = 0; i < NUM_DOCAS; i++)
        for (j = 0; j < BAIAS_POR_DOCA; j++)
            matriz[i][j] = 0;              /* 0 indica baia livre */
}

float calcularPesoCubado(float compCm, float largCm, float altCm) {
    float volumeM3 = (compCm / 100.0f) * (largCm / 100.0f) * (altCm / 100.0f);
    return volumeM3 * FATOR_CUBAGEM;
}

float definirPesoTaxavel(float pesoReal, float pesoCubado) {
    if (pesoCubado > pesoReal)
        return pesoCubado;
    return pesoReal;
}

float calcularValorFrete(float pesoTaxavel, int doca) {
    return TAXA_BASE[doca - 1] + (pesoTaxavel * TARIFA_POR_KG);
}

int alocarBaia(int matriz[NUM_DOCAS][BAIAS_POR_DOCA], int doca, int id) {
    int j;
    for (j = 0; j < BAIAS_POR_DOCA; j++) {
        if (matriz[doca - 1][j] == 0) {
            matriz[doca - 1][j] = id;
            return j + 1;                  /* numero da baia (1 a 5) */
        }
    }
    return -1;                             /* doca lotada */
}

void cadastrarEncomenda(Encomenda lista[], int *total, int matriz[NUM_DOCAS][BAIAS_POR_DOCA]) {
    Encomenda nova;
    int i;

    if (*total >= MAX_ENCOMENDAS) {
        printf("Limite de %d encomendas atingido. Salve e reinicie o lote.\n", MAX_ENCOMENDAS);
        return;
    }
    nova.id = (*total) + 1;
    printf("\n--- Volume #%d ---\n", nova.id);
    do {
        printf("Codigo de rastreio (13 caracteres, ex.: LT908172635BR): ");
        scanf("%13s", nova.codigoRastreio);
        limparBuffer();
    } while (strlen(nova.codigoRastreio) != 13);

    nova.pesoRealKg    = lerFloatPositivo("Peso real na balanca (kg): ");
    nova.comprimentoCm = lerFloatPositivo("Comprimento (cm): ");
    nova.larguraCm     = lerFloatPositivo("Largura (cm): ");
    nova.alturaCm      = lerFloatPositivo("Altura (cm): ");

    printf("Regioes: ");
    for (i = 0; i < NUM_DOCAS; i++)
        printf("%d-%s  ", i + 1, NOMES_REGIOES[i]);
    nova.doca = lerInteiroFaixa("\nDoca de destino: ", 1, NUM_DOCAS);

    nova.baia = alocarBaia(matriz, nova.doca, nova.id);
    if (nova.baia == -1) {
        printf("Doca %d lotada. Expeca a doca antes de triar novos volumes.\n", nova.doca);
        return;
    }
    nova.pesoCubadoKg  = calcularPesoCubado(nova.comprimentoCm, nova.larguraCm, nova.alturaCm);
    nova.pesoTaxavelKg = definirPesoTaxavel(nova.pesoRealKg, nova.pesoCubadoKg);
    nova.valorFrete    = calcularValorFrete(nova.pesoTaxavelKg, nova.doca);
    nova.expedida      = 0;

    lista[*total] = nova;
    (*total)++;
    printf("Peso cubado: %.2f kg | Taxavel: %.2f kg | Frete: R$ %.2f | Doca %d, baia %d\n",
           nova.pesoCubadoKg, nova.pesoTaxavelKg, nova.valorFrete, nova.doca, nova.baia);
}

void exibirRelatorio(const Encomenda lista[], int total) {
    int i;
    float somaFrete = 0.0f, somaPeso = 0.0f;
    if (total == 0) {
        printf("Nenhuma encomenda triada.\n");
        return;
    }
    printf("\n%-3s %-14s %8s %8s %8s %6s %10s\n",
           "ID", "RASTREIO", "P.REAL", "P.CUB", "TAXAVEL", "LOCAL", "FRETE");
    for (i = 0; i < total; i++) {
        printf("%-3d %-14s %8.2f %8.2f %8.2f  D%d-B%d %10.2f\n",
               lista[i].id, lista[i].codigoRastreio, lista[i].pesoRealKg,
               lista[i].pesoCubadoKg, lista[i].pesoTaxavelKg,
               lista[i].doca, lista[i].baia, lista[i].valorFrete);
        somaFrete += lista[i].valorFrete;
        somaPeso += lista[i].pesoTaxavelKg;
    }
    printf("Volumes: %d | Peso taxavel total: %.2f kg | Receita: R$ %.2f\n",
           total, somaPeso, somaFrete);
}

void exibirMapaDocas(int matriz[NUM_DOCAS][BAIAS_POR_DOCA]) {
    int i, j, ocupadas;
    printf("\n===== MAPA DE OCUPACAO DAS DOCAS =====\n");
    for (i = 0; i < NUM_DOCAS; i++) {
        ocupadas = 0;
        printf("Doca %d %-15s|", i + 1, NOMES_REGIOES[i]);
        for (j = 0; j < BAIAS_POR_DOCA; j++) {
            if (matriz[i][j] == 0) {
                printf(" LIVRE |");
            } else {
                printf(" #%03d  |", matriz[i][j]);
                ocupadas++;
            }
        }
        printf(" %d/%d\n", ocupadas, BAIAS_POR_DOCA);
    }
}

void expedirDoca(Encomenda lista[], int total, int matriz[NUM_DOCAS][BAIAS_POR_DOCA]) {
    int i, j;
    int doca = lerInteiroFaixa("Doca embarcada (1 a 4): ", 1, NUM_DOCAS);
    for (j = 0; j < BAIAS_POR_DOCA; j++)
        matriz[doca - 1][j] = 0;
    for (i = 0; i < total; i++)
        if (lista[i].doca == doca)
            lista[i].expedida = 1;
    printf("Doca %d liberada para novo carregamento.\n", doca);
}

int salvarManifesto(const Encomenda lista[], int total) {
    int i;
    FILE *arq = fopen(ARQUIVO_MANIFESTO, "w");
    if (arq == NULL) {
        printf("Erro ao abrir %s para escrita.\n", ARQUIVO_MANIFESTO);
        return 0;
    }
    for (i = 0; i < total; i++) {
        fprintf(arq, "%d;%s;%.2f;%.1f;%.1f;%.1f;%.2f;%.2f;%.2f;%d;%d;%d\n",
                lista[i].id, lista[i].codigoRastreio, lista[i].pesoRealKg,
                lista[i].comprimentoCm, lista[i].larguraCm, lista[i].alturaCm,
                lista[i].pesoCubadoKg, lista[i].pesoTaxavelKg,
                lista[i].valorFrete, lista[i].doca, lista[i].baia,
                lista[i].expedida);
    }
    fclose(arq);
    return 1;
}

int carregarManifesto(Encomenda lista[], int matriz[NUM_DOCAS][BAIAS_POR_DOCA]) {
    int total = 0;
    Encomenda e;
    FILE *arq = fopen(ARQUIVO_MANIFESTO, "r");
    if (arq == NULL)
        return 0;                          /* primeiro uso: arquivo ainda nao existe */
    while (total < MAX_ENCOMENDAS &&
           fscanf(arq, "%d;%13[^;];%f;%f;%f;%f;%f;%f;%f;%d;%d;%d\n",
                  &e.id, e.codigoRastreio, &e.pesoRealKg, &e.comprimentoCm,
                  &e.larguraCm, &e.alturaCm, &e.pesoCubadoKg, &e.pesoTaxavelKg,
                  &e.valorFrete, &e.doca, &e.baia, &e.expedida) == 12) {
        lista[total] = e;
        if (!e.expedida && e.doca >= 1 && e.doca <= NUM_DOCAS && e.baia >= 1 && e.baia <= BAIAS_POR_DOCA)
            matriz[e.doca - 1][e.baia - 1] = e.id;
        total++;
    }
    fclose(arq);
    return total;
}
