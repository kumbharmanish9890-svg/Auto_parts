# Om Sai Auto Parts - backend

## Run
1. `docker compose up -d`   (starts PostgreSQL)
2. `mvn spring-boot:run`    (Flyway creates the tables and sample parts)
3. Try it: http://localhost:8080/api/parts/suggest?q=bra
4. API docs: http://localhost:8080/swagger-ui.html

## Next
Customers/vehicles -> job cards -> billing + PDF -> SMS -> payments -> garages.
