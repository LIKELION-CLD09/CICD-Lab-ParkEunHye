# 멀티 스테이지 빌드
# Stage 1: JDK 21 환경에서 Gradle JAR 빌드 : 애플리케이션을 실행할 수 있는 파일로 만드는 단계
FROM eclipse-temurin:21-jdk AS builder
WORKDIR /workspace
COPY gradlew .
COPY gradle gradle
COPY build.gradle settings.gradle ./
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew
COPY src src
RUN ./gradlew clean bootJar -x test --no-daemon

# Stage 2: 경량 JRE 21 실행 환경 : 스테이지 1에서 만든 jar 파일만 가져와서 실제 애플리케이션을 실행하는 단계
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=builder /workspace/build/libs/*.jar /app/app.jar
ARG APP_VERSION=v1
ENV APP_VERSION=${APP_VERSION}
ENV APP_COLOR=blue
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]