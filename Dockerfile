
FROM eclipse-temurin:21-jdk

WORKDIR /app

COPY src/Main.java .

RUN javac Main.java

EXPOSE 8081

CMD ["java", "Main"]
