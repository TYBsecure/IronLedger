FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B -q package

FROM eclipse-temurin:21-jre
RUN useradd --create-home appuser
WORKDIR /data
RUN chown appuser:appuser /data
COPY --from=build /build/target/ironledger.jar /app/ironledger.jar
USER appuser
ENTRYPOINT ["java", "-jar", "/app/ironledger.jar"]