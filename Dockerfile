
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY target/app.jar app.jar

CMD ["java", "-cp", "app.jar", "com.example.maven_github.GradeCalculator"]
