# Step 1: Use Maven image to build the JAR
FROM maven:3.9.6-eclipse-temurin-17 AS build

# Set working directory
WORKDIR /app

# Copy pom.xml and download dependencies (for build cache optimization)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy the rest of the source code and build the JAR
COPY src ./src
RUN mvn clean package -DskipTests

# Step 2: Use lightweight JDK to run the application
FROM eclipse-temurin:17-jdk-alpine

WORKDIR /app

# Copy the built JAR from previous stage
COPY --from=build /app/target/*.jar app.jar

# Expose Spring Boot’s default port
EXPOSE 8080
ENV PORT 8080
ENTRYPOINT ["java","-jar","/app/app.jar","--server.port=${PORT}"]

