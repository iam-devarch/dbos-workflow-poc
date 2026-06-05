# ============================================================
# Multi-stage build — keeps final image small
# Stage 1: build with Maven
# Stage 2: run with minimal JRE
# ============================================================

# --- Build stage ---
FROM eclipse-temurin:23-jdk AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests --no-transfer-progress

# --- Run stage ---
FROM eclipse-temurin:23-jre
WORKDIR /app

# Non-root user for security
RUN groupadd -r dbos && useradd -r -g dbos dbos
USER dbos

COPY --from=builder /build/target/*.jar app.jar

EXPOSE 7070

ENTRYPOINT ["java", \
  "-Djava.security.egd=file:/dev/./urandom", \
  "-Dserver.port=${SERVER_PORT:7070}", \
  "-jar", "app.jar"]
