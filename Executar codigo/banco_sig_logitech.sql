-- PARTE 1 (DDL): CRIACAO DAS TABELAS EM 3FN
CREATE TABLE tb_localidade (
    cep         CHAR(8)      PRIMARY KEY,
    logradouro  VARCHAR(120) NOT NULL,
    bairro      VARCHAR(60)  NOT NULL,
    cidade      VARCHAR(60)  NOT NULL,
    uf          CHAR(2)      NOT NULL
);

CREATE TABLE tb_cliente (
    id_cliente         SERIAL       PRIMARY KEY,
    tipo_pessoa        CHAR(1)      NOT NULL CHECK (tipo_pessoa IN ('F','J')),
    nome_razao         VARCHAR(120) NOT NULL,
    cpf_cnpj           VARCHAR(14)  NOT NULL UNIQUE,
    email              VARCHAR(100) NOT NULL,
    telefone           VARCHAR(15),
    cep                CHAR(8)      NOT NULL REFERENCES tb_localidade(cep),
    numero             VARCHAR(10)  NOT NULL,
    complemento        VARCHAR(40),
    aceite_marketing   BOOLEAN      NOT NULL DEFAULT FALSE,
    data_aceite        TIMESTAMP,
    data_cadastro      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tb_centro_distribuicao (
    id_cd        SERIAL      PRIMARY KEY,
    nome_filial  VARCHAR(80) NOT NULL,
    cep          CHAR(8)     NOT NULL REFERENCES tb_localidade(cep),
    qtd_docas    INT         NOT NULL CHECK (qtd_docas > 0)
);

CREATE TABLE tb_motorista (
    id_motorista   SERIAL       PRIMARY KEY,
    nome_completo  VARCHAR(100) NOT NULL,
    numero_cnh     VARCHAR(11)  NOT NULL UNIQUE,
    categoria_cnh  VARCHAR(2)   NOT NULL CHECK (categoria_cnh IN ('C','D','E')),
    vinculo        VARCHAR(10)  NOT NULL CHECK (vinculo IN ('PROPRIO','AGREGADO')),
    ativo          BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE tb_veiculo (
    id_veiculo      SERIAL        PRIMARY KEY,
    placa           CHAR(7)       NOT NULL UNIQUE,
    modelo          VARCHAR(60)   NOT NULL,
    capacidade_kg   NUMERIC(10,2) NOT NULL CHECK (capacidade_kg > 0),
    status_veiculo  VARCHAR(15)   NOT NULL DEFAULT 'DISPONIVEL'
                    CHECK (status_veiculo IN ('DISPONIVEL','EM_VIAGEM','MANUTENCAO'))
);

CREATE TABLE tb_viagem (
    id_viagem          SERIAL      PRIMARY KEY,
    id_motorista       INT         NOT NULL REFERENCES tb_motorista(id_motorista),
    id_veiculo         INT         NOT NULL REFERENCES tb_veiculo(id_veiculo),
    id_cd_origem       INT         NOT NULL REFERENCES tb_centro_distribuicao(id_cd),
    id_cd_destino      INT         NOT NULL REFERENCES tb_centro_distribuicao(id_cd),
    data_saida         TIMESTAMP,
    data_chegada_prev  TIMESTAMP,
    status_viagem      VARCHAR(15) NOT NULL DEFAULT 'PLANEJADA'
                       CHECK (status_viagem IN ('PLANEJADA','EM_TRANSITO','CONCLUIDA','CANCELADA')),
    CHECK (id_cd_origem <> id_cd_destino)
);

CREATE TABLE tb_encomenda (
    id_encomenda     SERIAL        PRIMARY KEY,
    cod_rastreio     CHAR(13)      NOT NULL UNIQUE,
    id_cliente_rem   INT           NOT NULL REFERENCES tb_cliente(id_cliente),
    id_cliente_dest  INT           NOT NULL REFERENCES tb_cliente(id_cliente),
    id_viagem        INT           REFERENCES tb_viagem(id_viagem),
    comprimento_cm   NUMERIC(6,1)  NOT NULL CHECK (comprimento_cm > 0),
    largura_cm       NUMERIC(6,1)  NOT NULL CHECK (largura_cm > 0),
    altura_cm        NUMERIC(6,1)  NOT NULL CHECK (altura_cm > 0),
    peso_real_kg     NUMERIC(8,2)  NOT NULL CHECK (peso_real_kg > 0),
    peso_cubado_kg   NUMERIC(8,2)  NOT NULL CHECK (peso_cubado_kg > 0),
    valor_frete      NUMERIC(10,2) NOT NULL CHECK (valor_frete >= 0),
    doca_alocada     SMALLINT      NOT NULL CHECK (doca_alocada BETWEEN 1 AND 4),
    status_atual     VARCHAR(20)   NOT NULL DEFAULT 'EM_TRIAGEM'
);

CREATE TABLE tb_historico_rastreio (
    id_historico      BIGSERIAL    PRIMARY KEY,
    id_encomenda      INT          NOT NULL REFERENCES tb_encomenda(id_encomenda),
    data_hora_evento  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    local_evento      VARCHAR(100) NOT NULL,
    status_evento     VARCHAR(20)  NOT NULL
);

CREATE INDEX idx_historico_encomenda ON tb_historico_rastreio (id_encomenda, data_hora_evento);
CREATE INDEX idx_encomenda_viagem ON tb_encomenda (id_viagem);

-- PARTE 2 (DML): CARGA DE DADOS DE EXEMPLO
INSERT INTO tb_localidade VALUES
 ('13069380', 'Rua Sinfronio Martins de Andrade', 'Jardim Santa Monica', 'Campinas', 'SP'),
 ('81280330', 'Rua Joao Bettega', 'Portao', 'Curitiba', 'PR'),
 ('80420090', 'Avenida Sete de Setembro', 'Centro', 'Curitiba', 'PR');

INSERT INTO tb_cliente (tipo_pessoa, nome_razao, cpf_cnpj, email, telefone, cep, numero)
VALUES ('J', 'EletroSul Industria S.A.', '12345678000190', 'log@eletrosul.com', '1932001100', '13069380', '1500'),
       ('F', 'Mariana Costa',            '34567890122',    'mariana@email.com', '41999887766', '80420090', '210');

INSERT INTO tb_centro_distribuicao (nome_filial, cep, qtd_docas) VALUES
 ('CD Matriz Campinas', '13069380', 12),
 ('CD Filial Curitiba', '81280330', 8);

INSERT INTO tb_motorista (nome_completo, numero_cnh, categoria_cnh, vinculo)
VALUES ('Joao Pereira Lima', '04512378911', 'E', 'PROPRIO');

INSERT INTO tb_veiculo (placa, modelo, capacidade_kg) VALUES ('BRA2E19', 'VW Delivery 11.180', 6500);

INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_chegada_prev)
VALUES (1, 1, 1, 2, CURRENT_TIMESTAMP + INTERVAL '9 hours');

INSERT INTO tb_encomenda (cod_rastreio, id_cliente_rem, id_cliente_dest, comprimento_cm, largura_cm,
                          altura_cm, peso_real_kg, peso_cubado_kg, valor_frete, doca_alocada)
VALUES ('LT908172635BR', 1, 2, 60, 50, 40, 18.50, 36.00, 137.00, 2);

INSERT INTO tb_historico_rastreio (id_encomenda, local_evento, status_evento)
VALUES (1, 'CD Matriz Campinas', 'EM_TRIAGEM');

-- Transacao: embarque da encomenda na viagem (tudo ou nada, propriedade ACID)
BEGIN;
UPDATE tb_viagem    SET status_viagem = 'EM_TRANSITO', data_saida = CURRENT_TIMESTAMP WHERE id_viagem = 1;
UPDATE tb_veiculo   SET status_veiculo = 'EM_VIAGEM' WHERE id_veiculo = 1;
UPDATE tb_encomenda SET id_viagem = 1, status_atual = 'EM_TRANSITO' WHERE cod_rastreio = 'LT908172635BR';
INSERT INTO tb_historico_rastreio (id_encomenda, local_evento, status_evento)
VALUES (1, 'Rodovia dos Bandeirantes', 'EM_TRANSITO');
COMMIT;

-- PARTE 3 (DQL): CONSULTAS
-- Consulta 1: historico de rastreio exibido no portal publico
SELECT e.cod_rastreio, h.data_hora_evento, h.local_evento, h.status_evento
FROM tb_encomenda e
JOIN tb_historico_rastreio h ON h.id_encomenda = e.id_encomenda
WHERE e.cod_rastreio = 'LT908172635BR'
ORDER BY h.data_hora_evento;

-- Consulta 2: faturamento e peso taxavel por rota (relatorio gerencial do RF06)
SELECT o.nome_filial AS origem, d.nome_filial AS destino,
       COUNT(e.id_encomenda) AS volumes,
       SUM(GREATEST(e.peso_real_kg, e.peso_cubado_kg)) AS peso_taxavel_kg,
       SUM(e.valor_frete) AS faturamento
FROM tb_viagem v
JOIN tb_centro_distribuicao o ON o.id_cd = v.id_cd_origem
JOIN tb_centro_distribuicao d ON d.id_cd = v.id_cd_destino
JOIN tb_encomenda e ON e.id_viagem = v.id_viagem
GROUP BY o.nome_filial, d.nome_filial
ORDER BY faturamento DESC;
