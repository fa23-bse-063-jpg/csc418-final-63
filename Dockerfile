
FROM amazoncorretto:17-alpine

WORKDIR /app

COPY target/shopcalc.jar app.jar

ENV REG_NO=FA23-BSE-063

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
