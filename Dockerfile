# -------------------------------------------------------------
# Estágio 1: Compilação e geração do banco de dados oficial
# -------------------------------------------------------------
FROM eclipse-temurin:25-jdk AS builder

WORKDIR /app

# Copia arquivos do Maven Wrapper e dependências
COPY mvnw mvnw.cmd pom.xml ./
COPY .mvn .mvn

# Dá permissão de execução ao wrapper
RUN chmod +x ./mvnw

# Baixa as dependências do Maven
RUN ./mvnw dependency:go-offline -B || true

# Copia o código-fonte e configurações
COPY src ./src
COPY flyway ./flyway

# Cria a pasta do banco e roda as migrações do Flyway
RUN mkdir -p ./calculadora/db && \
    ./mvnw flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --batch-mode --errors

# Compila o projeto e gera o arquivo JAR
RUN ./mvnw clean package -DskipTests --batch-mode

# -------------------------------------------------------------
# Estágio 2: Imagem final leve para execução no Render
# -------------------------------------------------------------
FROM eclipse-temurin:25-jre

WORKDIR /app

# Copia o JAR compilado e o banco SQLite gerado
COPY --from=builder /app/target/*.jar ./api-regime-geral.jar
COPY --from=builder /app/calculadora/db ./calculadora/db

# Expõe as portas
EXPOSE 8080 10000

# Executa com perfil offline e ajusta a porta dinamicamente pelo Render ($PORT)
ENTRYPOINT ["sh", "-c", "java -Dspring.profiles.active=offline -Dserver.port=${PORT:-8080} -jar api-regime-geral.jar"]
