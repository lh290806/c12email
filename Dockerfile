# Stage 1: Build WAR with Maven and JDK 25
FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /app

COPY pom.xml .
RUN mvn dependency:resolve -B

COPY src ./src
RUN mvn clean package -DskipTests -B && \
    mvn dependency:copy-dependencies -DincludeArtifactIds=postgresql -DoutputDirectory=/app/tomcat-lib -B

# Stage 2: Run on Tomcat 10.1 with JRE 25
FROM tomcat:10.1-jre25-temurin-noble

# Remove default Tomcat webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Put PostgreSQL JDBC driver in Tomcat lib so Container JNDI Resource (context.xml) can load it
COPY --from=build /app/tomcat-lib/*.jar /usr/local/tomcat/lib/

# Deploy WAR as ROOT.war so the app is served at /
COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

# Entrypoint configures Render's $PORT and optional DB_* env vars
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 8080
CMD ["/usr/local/bin/docker-entrypoint.sh"]
