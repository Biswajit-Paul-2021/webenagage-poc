# Stage 1: Base with dependencies only (better caching)
FROM gradle:9.3.0-jdk21-alpine AS dependencies

WORKDIR /app

# Copy only files needed for dependency resolution
COPY build.gradle.kts settings.gradle.kts ./
COPY gradle/wrapper/gradle-wrapper.properties gradle/wrapper/

# Download dependencies (creates layer cache)
RUN gradle dependencies --no-daemon || return 0

# Stage 2: Build the application
FROM dependencies AS builder

# Copy remaining source code
COPY src ./src

# Build the application
RUN gradle clean build

# Stage 3: Extract layers for faster startup (Spring Boot 2.3+)
FROM builder AS extractor

WORKDIR /app

RUN #java -Djarmode=layertools -jar build/libs/*.jar extract --destination extracted

# Stage 4: Final runtime image
FROM eclipse-temurin:21-jre-alpine

RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

WORKDIR /app

COPY --from=builder --chown=spring:spring /app/build/libs/*.jar app.jar

# Copy extracted layers
#COPY --from=extractor /app/extracted/dependencies/ ./
#COPY --from=extractor /app/extracted/spring-boot-loader/ ./
#COPY --from=extractor /app/extracted/snapshot-dependencies/ ./
#COPY --from=extractor /app/extracted/application/ ./

# JVM optimization for containers
#ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError -XX:InitialRAMPercentage=50.0"

EXPOSE 8080

ENTRYPOINT ["java", "-jar","app.jar"]