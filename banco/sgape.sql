SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS sgape_estudos
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sgape_estudos;


CREATE TABLE IF NOT EXISTS Categoria (
    idCategoria INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(60) NOT NULL,

    CONSTRAINT pk_categoria PRIMARY KEY (idCategoria),
    CONSTRAINT uq_categoria_nome UNIQUE (nome)

) ENGINE = InnoDB;


CREATE TABLE IF NOT EXISTS Administrador (
    idUsuario INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    login VARCHAR(50) NOT NULL,
    senhaHash VARCHAR(255) NOT NULL,

    CONSTRAINT pk_administrador PRIMARY KEY (idUsuario),
    CONSTRAINT uq_administrador_login UNIQUE (login)

) ENGINE = InnoDB;


CREATE TABLE IF NOT EXISTS Objeto (
    idObjeto INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(500) NOT NULL,
    dataEncontrado DATE NOT NULL,
    localEncontrado VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Disponível',
    imagem MEDIUMBLOB NULL,
    idCategoria INT UNSIGNED NOT NULL,
    idUsuarioCadastro INT UNSIGNED NOT NULL,

    CONSTRAINT pk_objeto PRIMARY KEY (idObjeto),

    CONSTRAINT fk_objeto_categoria
        FOREIGN KEY (idCategoria)
        REFERENCES Categoria (idCategoria)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_objeto_usuario
        FOREIGN KEY (idUsuarioCadastro)
        REFERENCES Administrador (idUsuario)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT ck_objeto_status
        CHECK (
            status IN ('Disponível', 'Devolvido', 'Cancelado')
        ),

    CONSTRAINT ck_objeto_nome
        CHECK (CHAR_LENGTH(TRIM(nome)) > 0),

    CONSTRAINT ck_objeto_descricao
        CHECK (CHAR_LENGTH(TRIM(descricao)) > 0),

    CONSTRAINT ck_objeto_local
        CHECK (CHAR_LENGTH(TRIM(localEncontrado)) > 0),

    CONSTRAINT ck_objeto_imagem
        CHECK (
            imagem IS NULL
            OR LENGTH(imagem) BETWEEN 1 AND 2097152
        ),

    INDEX idx_objeto_status (status),
    INDEX idx_objeto_categoria (idCategoria)

) ENGINE = InnoDB;


CREATE TABLE IF NOT EXISTS Devolucao (
    idDevolucao INT UNSIGNED NOT NULL AUTO_INCREMENT,
    dataDevolucao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    nomeAluno VARCHAR(100) NULL,
    matricula VARCHAR(20) NULL,
    telefone VARCHAR(20) NULL,
    idObjeto INT UNSIGNED NOT NULL,
    idUsuario INT UNSIGNED NOT NULL,

    CONSTRAINT pk_devolucao PRIMARY KEY (idDevolucao),

    CONSTRAINT uq_devolucao_objeto UNIQUE (idObjeto),

    CONSTRAINT fk_devolucao_objeto
        FOREIGN KEY (idObjeto)
        REFERENCES Objeto (idObjeto)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_devolucao_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES Administrador (idUsuario)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT ck_devolucao_dados_aluno
        CHECK (
            (
                nomeAluno IS NULL
                AND matricula IS NULL
                AND telefone IS NULL
            )
            OR
            (
                nomeAluno IS NOT NULL
                AND matricula IS NOT NULL
                AND telefone IS NOT NULL
                AND CHAR_LENGTH(TRIM(nomeAluno)) > 0
                AND matricula REGEXP '^[0-9]{1,20}$'
                AND telefone REGEXP '^[0-9]{10,11}$'
            )
        ),

    INDEX idx_devolucao_data (dataDevolucao)

) ENGINE = InnoDB;


INSERT IGNORE INTO Categoria (nome) VALUES
    ('Material escolar'),
    ('Vestuário e acessórios'),
    ('Eletrônicos'),
    ('Garrafas e recipientes'),
    ('Chaves'),
    ('Outros');


CREATE OR REPLACE VIEW vw_categoria_publica AS
    SELECT idCategoria, nome
    FROM Categoria;


CREATE OR REPLACE VIEW vw_objeto_publico AS
    SELECT
        o.idObjeto,
        o.nome,
        o.descricao,
        c.idCategoria,
        c.nome AS categoria,
        o.dataEncontrado,
        o.localEncontrado,
        (o.imagem IS NOT NULL) AS temImagem
    FROM Objeto o
    JOIN Categoria c
        ON c.idCategoria = o.idCategoria
    WHERE o.status = 'Disponível';


CREATE OR REPLACE VIEW vw_imagem_publica AS
    SELECT idObjeto, imagem
    FROM Objeto
    WHERE status = 'Disponível'
        AND imagem IS NOT NULL;


CREATE USER IF NOT EXISTS
    'sgape_estudos_quiosque'@'%'
    IDENTIFIED BY RANDOM PASSWORD
    ACCOUNT LOCK;


CREATE USER IF NOT EXISTS
    'sgape_estudos_admin'@'%'
    IDENTIFIED BY RANDOM PASSWORD
    ACCOUNT LOCK;


GRANT SELECT
    ON sgape_estudos.vw_categoria_publica
    TO 'sgape_estudos_quiosque'@'%';

GRANT SELECT
    ON sgape_estudos.vw_objeto_publico
    TO 'sgape_estudos_quiosque'@'%';

GRANT SELECT
    ON sgape_estudos.vw_imagem_publica
    TO 'sgape_estudos_quiosque'@'%';


GRANT SELECT
    ON sgape_estudos.Categoria
    TO 'sgape_estudos_admin'@'%';

GRANT SELECT
    ON sgape_estudos.Administrador
    TO 'sgape_estudos_admin'@'%';

GRANT SELECT, INSERT, UPDATE
    ON sgape_estudos.Objeto
    TO 'sgape_estudos_admin'@'%';

GRANT SELECT, INSERT
    ON sgape_estudos.Devolucao
    TO 'sgape_estudos_admin'@'%';