-- SIG-LogiTech | dados ficticios para demonstracao
-- Executar DEPOIS do banco_sig_logitech.sql (Apendice B). Nada aqui altera aquele script.
-- Nomes, documentos, e-mails e telefones sao inventados. CPFs e CNPJs tem digito verificador
-- propositalmente invalido, para nao coincidirem com documentos reais.
-- Frete calculado com as mesmas regras do triagem.c: peso cubado = m3 x 300; frete = taxa da regiao + taxavel x 2,75
-- (o frete usa o peso cubado sem arredondar, como o programa em C; o peso_cubado_kg gravado tem 2 casas).
SET client_encoding = 'UTF8';
BEGIN;

INSERT INTO tb_localidade (cep, logradouro, bairro, cidade, uf) VALUES
 ('04543011', 'Rua Funchal', 'Vila Olimpia', 'Sao Paulo', 'SP'),
 ('91350240', 'Avenida Assis Brasil', 'Passo d''Areia', 'Porto Alegre', 'RS'),
 ('74670030', 'Avenida Perimetral Norte', 'Jardim Diamantina', 'Goiania', 'GO'),
 ('50781000', 'Avenida Recife', 'Jiquia', 'Recife', 'PE'),
 ('13087500', 'Rua das Industrias', 'Parque Rural Fazenda Santa Candida', 'Campinas', 'SP'),
 ('13209000', 'Avenida Antonio Frederico Ozanam', 'Vila Rio Branco', 'Jundiai', 'SP'),
 ('01310000', 'Avenida Paulista', 'Bela Vista', 'Sao Paulo', 'SP'),
 ('52011000', 'Rua da Aurora', 'Boa Vista', 'Recife', 'PE'),
 ('40110000', 'Avenida Sete de Setembro', 'Centro', 'Salvador', 'BA'),
 ('60165080', 'Avenida Beira Mar', 'Meireles', 'Fortaleza', 'CE'),
 ('74115030', 'Rua 9', 'Setor Oeste', 'Goiania', 'GO'),
 ('70390100', 'SHCS Quadra 502', 'Asa Sul', 'Brasilia', 'DF'),
 ('78005100', 'Avenida Getulio Vargas', 'Centro Norte', 'Cuiaba', 'MT'),
 ('90570020', 'Rua Ramiro Barcelos', 'Floresta', 'Porto Alegre', 'RS'),
 ('88015200', 'Rua Bocaiuva', 'Centro', 'Florianopolis', 'SC'),
 ('05402000', 'Rua Teodoro Sampaio', 'Pinheiros', 'Sao Paulo', 'SP'),
 ('22041001', 'Avenida Nossa Senhora de Copacabana', 'Copacabana', 'Rio de Janeiro', 'RJ'),
 ('30140071', 'Rua da Bahia', 'Lourdes', 'Belo Horizonte', 'MG'),
 ('86010000', 'Avenida Higienopolis', 'Centro', 'Londrina', 'PR'),
 ('80240000', 'Avenida Republica Argentina', 'Agua Verde', 'Curitiba', 'PR'),
 ('69005010', 'Avenida Eduardo Ribeiro', 'Centro', 'Manaus', 'AM'),
 ('90010000', 'Rua dos Andradas', 'Centro Historico', 'Porto Alegre', 'RS');

INSERT INTO tb_centro_distribuicao (nome_filial, cep, qtd_docas) VALUES
 ('CD Sao Paulo Capital', '04543011', 10),
 ('CD Porto Alegre', '91350240', 6),
 ('CD Goiania', '74670030', 6),
 ('CD Recife', '50781000', 8);

INSERT INTO tb_cliente (tipo_pessoa, nome_razao, cpf_cnpj, email, telefone, cep, numero, complemento, aceite_marketing, data_aceite, data_cadastro) VALUES
 ('J', 'Casa Verde Utilidades Ltda.', '15881399000135', 'logistica@casaverde.example', '1937451200', '13087500', '820', 'Galpao 3', FALSE, NULL, '2026-03-02 09:00:00'),
 ('J', 'TecnoPecas Industria de Componentes Ltda.', '86987973000182', 'expedicao@tecnopecas.example', '1145218800', '13209000', '1450', NULL, TRUE, '2026-03-13 10:00:00', '2026-03-13 10:00:00'),
 ('J', 'Livraria Pagina Viva Ltda.', '09114170000172', 'pedidos@paginaviva.example', '1132874410', '01310000', '1009', 'Loja 12', TRUE, '2026-03-24 11:00:00', '2026-03-24 11:00:00'),
 ('J', 'Farmacia Bem Estar Ltda.', '75364556000167', 'compras@bemestar.example', '6232415577', '74115030', '455', NULL, FALSE, NULL, '2026-04-04 12:00:00'),
 ('J', 'Mercado Sul Atacadista Ltda.', '81518844000121', 'recebimento@mercadosul.example', '5133029900', '90010000', '1200', NULL, FALSE, NULL, '2026-04-15 13:00:00'),
 ('J', 'Nordeste Moda e Confeccao Ltda.', '72940557000114', 'contato@nordestemoda.example', '8132241188', '52011000', '300', 'Sala 501', TRUE, '2026-04-26 14:00:00', '2026-04-26 14:00:00'),
 ('F', 'Ana Beatriz Rocha', '61698716878', 'ana.rocha@example.com', '81987654321', '52011000', '45', 'Apto 1203', TRUE, '2026-05-07 15:00:00', '2026-05-07 15:00:00'),
 ('F', 'Carlos Eduardo Nunes', '97684697812', 'carlos.nunes@example.com', '71991234567', '40110000', '1580', NULL, FALSE, NULL, '2026-05-18 09:00:00'),
 ('F', 'Fernanda Lima Duarte', '80932081941', 'fernanda.duarte@example.com', '85988776655', '60165080', '2200', 'Apto 804', TRUE, '2026-05-29 10:00:00', '2026-05-29 10:00:00'),
 ('F', 'Rafael Souza Martins', '67273177807', 'rafael.martins@example.com', '62999887766', '74115030', '120', 'Casa 2', FALSE, NULL, '2026-06-09 11:00:00'),
 ('F', 'Juliana Alves Pereira', '48648876673', 'juliana.pereira@example.com', '61981112233', '70390100', 'Bloco B', 'Sala 210', FALSE, NULL, '2026-06-20 12:00:00'),
 ('F', 'Pedro Henrique Castro', '34400297862', 'pedro.castro@example.com', '65992223344', '78005100', '870', NULL, TRUE, '2026-07-01 13:00:00', '2026-07-01 13:00:00'),
 ('F', 'Larissa Moreira Gomes', '75347787601', 'larissa.gomes@example.com', '51993334455', '90570020', '512', 'Apto 33', FALSE, NULL, '2026-07-12 14:00:00'),
 ('F', 'Thiago Ribeiro Santos', '80457178401', 'thiago.santos@example.com', '48994445566', '88015200', '1010', NULL, FALSE, NULL, '2026-07-23 15:00:00'),
 ('F', 'Beatriz Carvalho Lopes', '72671475188', 'beatriz.lopes@example.com', '11995556677', '05402000', '390', 'Apto 71', TRUE, '2026-08-03 09:00:00', '2026-08-03 09:00:00'),
 ('F', 'Lucas Ferreira Dias', '36270107955', 'lucas.dias@example.com', '21996667788', '22041001', '1220', 'Apto 905', FALSE, NULL, '2026-08-14 10:00:00'),
 ('F', 'Camila Teixeira Souza', '81933190877', 'camila.souza@example.com', '31997778899', '30140071', '1148', NULL, TRUE, '2026-08-25 11:00:00', '2026-08-25 11:00:00'),
 ('F', 'Gustavo Araujo Lima', '45205997258', 'gustavo.lima@example.com', '43998889900', '86010000', '260', NULL, FALSE, NULL, '2026-09-05 12:00:00'),
 ('F', 'Patricia Mendes Ramos', '83792984114', 'patricia.ramos@example.com', '41999990011', '80240000', '3100', 'Apto 1502', FALSE, NULL, '2026-09-16 13:00:00'),
 ('F', 'Diego Monteiro Silva', '62294866283', 'diego.silva@example.com', '92981230045', '69005010', '640', NULL, FALSE, NULL, '2026-09-27 14:00:00');

INSERT INTO tb_motorista (nome_completo, numero_cnh, categoria_cnh, vinculo, ativo) VALUES
 ('Marcos Antonio Barbosa', '83601610550', 'E', 'PROPRIO', TRUE),
 ('Sergio Luiz Fonseca', '08754751779', 'E', 'AGREGADO', TRUE),
 ('Renata Cristina Oliveira', '92298369579', 'D', 'PROPRIO', TRUE),
 ('Edson Pereira Campos', '31860320807', 'E', 'PROPRIO', TRUE),
 ('Valdir Gomes da Silva', '37028382226', 'C', 'AGREGADO', TRUE),
 ('Roberto Nascimento', '46861642524', 'D', 'AGREGADO', FALSE);

INSERT INTO tb_veiculo (placa, modelo, capacidade_kg, status_veiculo) VALUES
 ('RTA4F21', 'Mercedes-Benz Accelo 1016', 5200, 'EM_VIAGEM'),
 ('QWE7B88', 'VW Constellation 24.280', 14000, 'DISPONIVEL'),
 ('GHI3C45', 'Iveco Tector 11-190', 7000, 'EM_VIAGEM'),
 ('JKL9D12', 'Volvo VM 270', 16000, 'DISPONIVEL'),
 ('MNO2E67', 'Ford Cargo 816', 4500, 'DISPONIVEL'),
 ('PQR6G30', 'VW Delivery 9.170', 5000, 'MANUTENCAO');

-- Viagens: guardam a chave de demonstracao no comentario de cada linha
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '08754751779'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Matriz Campinas'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife'), '2026-11-19 05:30:00', '2026-11-21 18:00:00', 'CONCLUIDA');  -- V2
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '92298369579'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'GHI3C45'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Matriz Campinas'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Goiania'), '2026-11-27 06:00:00', '2026-11-28 16:00:00', 'EM_TRANSITO');  -- V3
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '31860320807'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'JKL9D12'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Matriz Campinas'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Porto Alegre'), '2026-11-22 04:00:00', '2026-11-23 14:00:00', 'CONCLUIDA');  -- V4
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '83601610550'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'RTA4F21'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Matriz Campinas'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Sao Paulo Capital'), '2026-11-28 07:15:00', '2026-11-28 10:30:00', 'EM_TRANSITO');  -- V5
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '08754751779'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Matriz Campinas'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife'), NULL, '2026-12-02 18:00:00', 'PLANEJADA');  -- V6
INSERT INTO tb_viagem (id_motorista, id_veiculo, id_cd_origem, id_cd_destino, data_saida, data_chegada_prev, status_viagem) VALUES ((SELECT id_motorista FROM tb_motorista WHERE numero_cnh = '37028382226'), (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'PQR6G30'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Filial Curitiba'), (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Porto Alegre'), NULL, '2026-11-26 12:00:00', 'CANCELADA');  -- V7

INSERT INTO tb_encomenda (cod_rastreio, id_cliente_rem, id_cliente_dest, id_viagem, comprimento_cm, largura_cm, altura_cm, peso_real_kg, peso_cubado_kg, valor_frete, doca_alocada, status_atual) VALUES
 ('LT100000101BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '61698716878'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife')), 40, 30, 25, 4.20, 9.00, 86.75, 4, 'ENTREGUE'),
 ('LT100000102BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '97684697812'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife')), 35, 25, 15, 3.10, 3.94, 72.83, 4, 'ENTREGUE'),
 ('LT100000103BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '72940557000114'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife')), 80, 60, 50, 32.00, 72.00, 260.00, 4, 'ENTREGUE'),
 ('LT100000104BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '80932081941'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'QWE7B88') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Recife')), 50, 40, 40, 9.80, 24.00, 128.00, 4, 'ENTREGUE'),
 ('LT100000105BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '81518844000121'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'JKL9D12') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Porto Alegre')), 100, 80, 60, 61.50, 144.00, 434.00, 2, 'ENTREGUE'),
 ('LT100000106BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '75347787601'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'JKL9D12') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Porto Alegre')), 30, 22, 10, 1.60, 1.98, 43.44, 2, 'ENTREGUE'),
 ('LT100000107BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '12345678000190'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '80457178401'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'JKL9D12') AND status_viagem = 'CONCLUIDA' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Porto Alegre')), 60, 45, 45, 14.00, 36.45, 138.24, 2, 'SAIU_PARA_ENTREGA'),
 ('LT100000108BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '67273177807'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'GHI3C45') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Goiania')), 45, 35, 30, 6.40, 14.18, 83.98, 3, 'EM_TRANSITO'),
 ('LT100000109BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '75364556000167'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'GHI3C45') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Goiania')), 70, 50, 40, 22.30, 42.00, 160.50, 3, 'EM_TRANSITO'),
 ('LT100000110BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '48648876673'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'GHI3C45') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Goiania')), 32, 24, 12, 2.40, 2.76, 52.60, 3, 'EM_TRANSITO'),
 ('LT100000111BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '12345678000190'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '34400297862'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'GHI3C45') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Goiania')), 90, 60, 70, 28.00, 113.40, 356.85, 3, 'EM_TRANSITO'),
 ('LT100000112BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '72671475188'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'RTA4F21') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Sao Paulo Capital')), 40, 40, 40, 7.50, 19.20, 77.80, 1, 'EM_TRANSITO'),
 ('LT100000113BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_viagem FROM tb_viagem WHERE id_veiculo = (SELECT id_veiculo FROM tb_veiculo WHERE placa = 'RTA4F21') AND status_viagem = 'EM_TRANSITO' AND id_cd_destino = (SELECT id_cd FROM tb_centro_distribuicao WHERE nome_filial = 'CD Sao Paulo Capital')), 55, 40, 35, 18.20, 23.10, 88.53, 1, 'EM_TRANSITO'),
 ('LT100000114BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '12345678000190'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '83792984114'), 1, 50, 50, 30, 11.00, 22.50, 99.88, 2, 'EM_TRANSITO'),
 ('LT100000115BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '45205997258'), 1, 28, 20, 8, 1.20, 1.34, 41.70, 2, 'EM_TRANSITO'),
 ('LT100000116BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '36270107955'), NULL, 60, 40, 40, 8.90, 28.80, 104.20, 1, 'EM_TRIAGEM'),
 ('LT100000117BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '81933190877'), NULL, 75, 55, 45, 25.40, 55.69, 178.14, 1, 'EM_TRIAGEM'),
 ('LT100000118BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '62294866283'), NULL, 36, 26, 18, 3.70, 5.05, 75.90, 4, 'EM_TRIAGEM'),
 ('LT100000119BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '12345678000190'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '72940557000114'), NULL, 120, 80, 60, 48.00, 172.80, 537.20, 4, 'EM_TRIAGEM'),
 ('LT100000120BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '15881399000135'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '61698716878'), NULL, 30, 30, 30, 2.80, 8.10, 84.28, 4, 'EM_TRIAGEM'),
 ('LT100000121BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '86987973000182'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '75347787601'), NULL, 65, 45, 40, 19.60, 35.10, 134.52, 2, 'EM_TRIAGEM'),
 ('LT100000122BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '09114170000172'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '48648876673'), NULL, 42, 30, 20, 4.10, 7.56, 65.79, 3, 'EM_TRIAGEM'),
 ('LT100000123BR', (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '12345678000190'), (SELECT id_cliente FROM tb_cliente WHERE cpf_cnpj = '67273177807'), NULL, 85, 65, 55, 37.50, 91.16, 295.70, 3, 'EM_TRIAGEM');

INSERT INTO tb_historico_rastreio (id_encomenda, data_hora_evento, local_evento, status_evento) VALUES
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000101BR'), '2026-11-18 15:30:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000101BR'), '2026-11-19 05:35:00', 'BR-116, Vitoria da Conquista (BA)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000101BR'), '2026-11-22 08:00:00', 'CD Recife', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000101BR'), '2026-11-22 12:00:00', 'Recife (PE)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000102BR'), '2026-11-18 16:20:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000102BR'), '2026-11-19 05:35:00', 'BR-116, Vitoria da Conquista (BA)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000102BR'), '2026-11-22 08:07:00', 'CD Recife', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000102BR'), '2026-11-22 12:23:00', 'Salvador (BA)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000103BR'), '2026-11-18 17:10:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000103BR'), '2026-11-19 05:35:00', 'BR-116, Vitoria da Conquista (BA)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000103BR'), '2026-11-22 08:14:00', 'CD Recife', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000103BR'), '2026-11-22 12:46:00', 'Recife (PE)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000104BR'), '2026-11-18 18:00:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000104BR'), '2026-11-19 05:35:00', 'BR-116, Vitoria da Conquista (BA)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000104BR'), '2026-11-22 08:21:00', 'CD Recife', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000104BR'), '2026-11-22 13:09:00', 'Fortaleza (CE)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000105BR'), '2026-11-21 18:00:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000105BR'), '2026-11-22 04:05:00', 'BR-116, Curitiba (PR)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000105BR'), '2026-11-24 04:28:00', 'CD Porto Alegre', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000105BR'), '2026-11-24 08:00:00', 'Porto Alegre (RS)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000106BR'), '2026-11-21 13:50:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000106BR'), '2026-11-22 04:05:00', 'BR-116, Curitiba (PR)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000106BR'), '2026-11-24 04:00:00', 'CD Porto Alegre', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000106BR'), '2026-11-24 08:23:00', 'Porto Alegre (RS)', 'ENTREGUE'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000107BR'), '2026-11-21 14:40:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000107BR'), '2026-11-22 04:05:00', 'BR-116, Curitiba (PR)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000107BR'), '2026-11-24 04:07:00', 'CD Porto Alegre', 'SAIU_PARA_ENTREGA'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000108BR'), '2026-11-26 17:30:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000108BR'), '2026-11-27 06:05:00', 'BR-050, Uberlandia (MG)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000109BR'), '2026-11-26 19:00:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000109BR'), '2026-11-27 06:05:00', 'BR-050, Uberlandia (MG)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000110BR'), '2026-11-26 19:50:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000110BR'), '2026-11-27 06:05:00', 'BR-050, Uberlandia (MG)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000111BR'), '2026-11-26 15:40:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000111BR'), '2026-11-27 06:05:00', 'BR-050, Uberlandia (MG)', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000112BR'), '2026-11-27 17:45:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000112BR'), '2026-11-28 07:20:00', 'Rodovia dos Bandeirantes', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000113BR'), '2026-11-27 19:15:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000113BR'), '2026-11-28 07:20:00', 'Rodovia dos Bandeirantes', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000114BR'), '2026-11-28 08:44:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000114BR'), '2026-11-28 13:35:00', 'Rodovia Regis Bittencourt', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000115BR'), '2026-11-28 08:47:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000115BR'), '2026-11-28 13:35:00', 'Rodovia Regis Bittencourt', 'EM_TRANSITO'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000116BR'), '2026-11-28 09:00:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000117BR'), '2026-11-28 09:17:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000118BR'), '2026-11-28 09:34:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000119BR'), '2026-11-28 09:51:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000120BR'), '2026-11-28 10:08:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000121BR'), '2026-11-28 10:25:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000122BR'), '2026-11-28 10:42:00', 'CD Matriz Campinas', 'EM_TRIAGEM'),
 ((SELECT id_encomenda FROM tb_encomenda WHERE cod_rastreio = 'LT100000123BR'), '2026-11-28 10:59:00', 'CD Matriz Campinas', 'EM_TRIAGEM');

COMMIT;
