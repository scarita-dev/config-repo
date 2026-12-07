# Evidencias - Laboratorio 15: Observabilidad

**Continuación del Laboratorio 14**  
Implementación de métricas con **Spring Boot Actuator + Micrometer + Prometheus + Grafana**.

---

## 1. Resumen de lo implementado

| Elemento | Cambio realizado |
|---|---|
| `pom.xml` de los 7 proyectos | Se agregó `org.springframework.boot:spring-boot-starter-actuator` (si no existía) y `io.micrometer:micrometer-registry-prometheus` sin duplicar dependencias. |
| `application.yml` / `application.yaml` locales | Se configuró `management` con exposición total de endpoints, detalle de health y exportación a Prometheus. |
| `config-repo/producto-service.yml` | Se agregó el bloque `management` con la misma configuración. |
| `config-repo/cliente-service.yml` | Se agregó el bloque `management` con la misma configuración. |
| `config-repo/categoria-service.yml` | Se agregó el bloque `management` con la misma configuración. |
| `config-repo/pedido-service.yml` | Se agregó el bloque `management` con la misma configuración. |
| `evidencias lab15/prometheus.yml` | Scrape cada `5s` contra `/actuator/prometheus` de todos los servicios. |
| `evidencias lab15/probar_endpoints.ps1` | Prueba automática de los 4 endpoints en los 4 microservicios. |
| `evidencias lab15/respuestas/` | Carpeta destino de las respuestas generadas por el script. |
| `evidencias lab15/capturas/` | Carpeta sugerida para guardar las capturas de pantalla. |

> **Nota de nombres:** en el repositorio del Laboratorio 14 el API Gateway se llama `gateway-server` y escucha en el puerto `8080`. En este documento y en `prometheus.yml` se identifica como **api-gateway**, que es el mismo componente.

> **Nota sobre Config Server:** el `config-server` apunta por defecto a la rama `main` del repositorio `config-repo`. Mientras la rama `lab15-observabilidad` no se fusione, la configuración remota seguirá siendo la de `main`. Para el laboratorio esto no impide ver las métricas porque cada `application.yml` local también contiene el bloque `management`. Si se desea probar la configuración remota de la nueva rama, se puede cambiar temporalmente `spring.cloud.config.server.git.default-label` a `lab15-observabilidad` o fusionar la rama en `main`.

### Puertos utilizados

| Servicio | Puerto |
|---|---:|
| config-server | 8888 |
| eureka-server | 8761 |
| api-gateway (`gateway-server`) | 8080 |
| categoria-service | 8082 |
| producto-service | 8083 |
| cliente-service | 8084 |
| pedido-service | 8085 |
| Prometheus | 9090 |
| Grafana | 3000 |

---

## 2. Orden exacto de arranque

Respetar este orden es importante porque los microservicios obtenienen su configuración del Config Server y se registran en Eureka.

### Paso 1 - Config Server (`localhost:8888`)

```powershell
cd config-server
mvn spring-boot:run
```

Verificar: <http://localhost:8888/actuator/health>

### Paso 2 - Eureka Server (`localhost:8761`)

```powershell
cd eureka-server
mvn spring-boot:run
```

Verificar: <http://localhost:8761/actuator/health>  
Panel de Eureka: <http://localhost:8761>

### Paso 3 - Microservicios

Arrancar cada uno en su propia terminal, esperando a que termine de iniciar antes del siguiente:

```powershell
# Terminal 1
cd categoria-service
mvn spring-boot:run

# Terminal 2
cd producto-service
mvn spring-boot:run

# Terminal 3
cd cliente-service
mvn spring-boot:run

# Terminal 4
cd pedido-service
mvn spring-boot:run
```

Verificar en Eureka que aparezcan registrados:
<http://localhost:8761>

### Paso 4 - API Gateway (`localhost:8080`)

```powershell
cd gateway-server
mvn spring-boot:run
```

Verificar: <http://localhost:8080/actuator/health>

### Paso 5 - Prometheus (`localhost:9090`)

1. Descargar Prometheus desde <https://prometheus.io/download/>.
2. Descomprimir, por ejemplo, en `C:\Prometheus`.
3. Copiar el archivo `evidencias lab15\prometheus.yml` sobre `C:\Prometheus\prometheus.yml`.
4. Abrir una consola en `C:\Prometheus` y ejecutar:

```powershell
cd C:\Prometheus
.\prometheus.exe --config.file=prometheus.yml
```

5. Abrir <http://localhost:9090>.
6. Consultar `up` en <http://localhost:9090/query> y revisar <http://localhost:9090/targets>.

### Paso 6 - Grafana (`localhost:3000`)

1. Descargar Grafana para Windows desde <https://grafana.com/grafana/download>.
2. Instalar con las opciones por defecto.
3. Iniciar el servicio o abrir Grafana desde el menú Inicio.
4. Abrir <http://localhost:3000>.
5. Ingresar con usuario `admin` y contraseña `admin`.
6. Cambiar la contraseña cuando Grafana lo solicite.

> **Resumen del orden:** Config Server → Eureka → Microservicios → Gateway → Prometheus → Grafana.

---

## 3. Ejecución del script de pruebas

Con los cuatro microservicios arrancados, desde la raíz del proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File ".\evidencias lab15\probar_endpoints.ps1"
```

El script consulta:

- `http://localhost:8083/actuator`, `/actuator/health`, `/actuator/metrics`, `/actuator/prometheus` (producto-service)
- `http://localhost:8084/actuator`, `/actuator/health`, `/actuator/metrics`, `/actuator/prometheus` (cliente-service)
- `http://localhost:8082/actuator`, `/actuator/health`, `/actuator/metrics`, `/actuator/prometheus` (categoria-service)
- `http://localhost:8085/actuator`, `/actuator/health`, `/actuator/metrics`, `/actuator/prometheus` (pedido-service)

Las salidas quedan en `evidencias lab15\respuestas\` con el formato:

```text
producto-service-actuator.json
producto-service-health.json
producto-service-metrics.json
producto-service-prometheus.txt
cliente-service-actuator.json
...
resumen_endpoints.csv
```

---

## 4. Capturas de pantalla a tomar

Guardar las imágenes en `evidencias lab15\capturas\` con el nombre sugerido.

### Actividad 1 - Endpoints de Actuator en los 4 servicios

Para **producto-service (8083)**, **cliente-service (8084)**, **categoria-service (8082)** y **pedido-service (8085)** tomar captura de:

| N.º | Captura sugerida | URL a mostrar |
|---:|---|---|
| 1 | `act1-producto-actuator.png` | `http://localhost:8083/actuator` |
| 2 | `act1-producto-health.png` | `http://localhost:8083/actuator/health` |
| 3 | `act1-producto-metrics.png` | `http://localhost:8083/actuator/metrics` |
| 4 | `act1-producto-prometheus.png` | `http://localhost:8083/actuator/prometheus` |
| 5 | `act1-cliente-actuator.png` | `http://localhost:8084/actuator` |
| 6 | `act1-cliente-health.png` | `http://localhost:8084/actuator/health` |
| 7 | `act1-cliente-metrics.png` | `http://localhost:8084/actuator/metrics` |
| 8 | `act1-cliente-prometheus.png` | `http://localhost:8084/actuator/prometheus` |
| 9 | `act1-categoria-actuator.png` | `http://localhost:8082/actuator` |
| 10 | `act1-categoria-health.png` | `http://localhost:8082/actuator/health` |
| 11 | `act1-categoria-metrics.png` | `http://localhost:8082/actuator/metrics` |
| 12 | `act1-categoria-prometheus.png` | `http://localhost:8082/actuator/prometheus` |
| 13 | `act1-pedido-actuator.png` | `http://localhost:8085/actuator` |
| 14 | `act1-pedido-health.png` | `http://localhost:8085/actuator/health` |
| 15 | `act1-pedido-metrics.png` | `http://localhost:8085/actuator/metrics` |
| 16 | `act1-pedido-prometheus.png` | `http://localhost:8085/actuator/prometheus` |

Capturas complementarias recomendadas:

- `act1-config-server-health.png` → `http://localhost:8888/actuator/health`
- `act1-eureka-health.png` → `http://localhost:8761/actuator/health`
- `act1-gateway-health.png` → `http://localhost:8080/actuator/health`
- `act1-script-respuestas.png` → consola con el resumen del script y carpeta `respuestas`.

### Actividad 2 - Prometheus recolectando métricas

| N.º | Captura sugerida | Qué debe verse |
|---:|---|---|
| 17 | `act2-prometheus-up.png` | Consulta `up` en <http://localhost:9090/query> mostrando las series de los servicios con valor `1`. |
| 18 | `act2-prometheus-targets.png` | Vista <http://localhost:9090/targets> con los 8 targets en estado **UP**. |
| 19 | `act2-prometheus-config.png` | Vista <http://localhost:9090/config> mostrando `scrape_interval: 5s` y `metrics_path: /actuator/prometheus`. |
| 20 | `act2-prometheus-graph.png` | Gráfico de una métrica, por ejemplo `http_server_requests_seconds_count` o `jvm_memory_used_bytes`. |
| 21 | `act2-prometheus-ejecucion.png` | Consola de Windows ejecutando `prometheus.exe --config.file=prometheus.yml`. |

> En `Targets` deben aparecer `prometheus`, `eureka-server`, `config-server`, `api-gateway`, `producto-service`, `categoria-service`, `cliente-service` y `pedido-service`, todos en **UP**.

### Actividad 3 - Conexión de Grafana con Prometheus

| N.º | Captura sugerida | Qué debe verse |
|---:|---|---|
| 22 | `act3-grafana-login.png` | Pantalla de inicio de sesión de <http://localhost:3000>. |
| 23 | `act3-grafana-home.png` | Página principal de Grafana después de iniciar sesión. |
| 24 | `act3-grafana-datasource-config.png` | `Connections → Data sources → Add data source → Prometheus` con la URL `http://localhost:9090`. |
| 25 | `act3-grafana-datasource-save-test.png` | Mensaje **“Data source successfully connected”** o **“Save & test”** exitoso. |
| 26 | `act3-grafana-explore.png` | `Explore` con la consulta `up` mostrando los servicios. |
| 27 | `act3-grafana-dashboard.png` | Panel o dashboard con métricas de los microservicios (opcional recomendado). |

---

## 5. Cinco conclusiones prácticas

1. **Actuator expone el estado interno de la aplicación de forma estandarizada.** Permitió verificar salud, métricas, variables de entorno y detalles de la aplicación mediante endpoints como `/actuator`, `/actuator/health` y `/actuator/metrics`, sin necesidad de escribir controladores propios. La propiedad `management.endpoints.web.exposure.include: "*"` fue clave para habilitar todos los endpoints, aunque en producción debe restringirse por seguridad.

2. **Micrometer funciona como una fachada de métricas independiente del proveedor.** Al agregar `micrometer-registry-prometheus`, las métricas de JVM, HTTP, base de datos y pool de conexiones se publicaron automáticamente en formato Prometheus, sin cambiar el código de negocio. Esto demuestra que la instrumentación puede mantenerse desacoplada del sistema de monitoreo elegido.

3. **Prometheus permite centralizar y consultar métricas de todos los microservicios.** Con un `scrape_interval` de 5 segundos y el endpoint `/actuator/prometheus`, Prometheus recolectó las métricas de los ocho targets. La consulta `up` y la vista `Targets` sirvieron para confirmar rápidamente qué servicios estaban disponibles y detectar fallos de conectividad o configuración.

4. **Grafana agrega valor cuando se conecta a una fuente de métricas confiable.** Al configurar Prometheus como Data Source (`http://localhost:9090`) y validar con “Save & test”, fue posible construir consultas y visualizaciones. Grafana no genera las métricas por sí sola: depende de Prometheus, por lo que primero debe garantizarse que los targets estén `UP`.

5. **La observabilidad debe planificarse como parte de la arquitectura.** Exponer todos los endpoints o dejar Prometheus sin restricciones es aceptable en un laboratorio, pero en producción se requiere seguridad, retención de datos, alertas y dashboards por servicio. La combinación Actuator + Micrometer + Prometheus + Grafana mostró un flujo completo: instrumentar, recolectar, almacenar y visualizar.

---

## 6. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| `/actuator` responde 404 | Falta la dependencia de Actuator o no se reinició el servicio | Verificar el `pom.xml`, ejecutar `mvn clean package` y reiniciar. |
| `/actuator/prometheus` responde 404 | Falta `micrometer-registry-prometheus` | Agregar la dependencia y reiniciar el servicio. |
| Prometheus muestra targets `DOWN` | Servicio apagado, puerto incorrecto o `metrics_path` equivocado | Revisar que el servicio esté arriba y que la URL `http://localhost:PUERTO/actuator/prometheus` responda. |
| `up` devuelve `0` para un servicio | Error de conexión o endpoint no disponible | Revisar la pestaña `Targets` y los logs del servicio. |
| Grafana no conecta con Prometheus | URL incorrecta o Prometheus apagado | Usar `http://localhost:9090` y verificar <http://localhost:9090/-/ready>. |
| El Config Server no entrega la configuración | El repositorio remoto no tiene los cambios o el perfil no coincide | Publicar los `.yml` en la rama correcta de `config-repo` y reiniciar el Config Server. |

---

## 7. Comandos Git sugeridos

> Ejecutar solo después de revisar los cambios. **No modificar ni eliminar la rama `main`.**

La carpeta de trabajo actual no tiene repositorio Git local. Estos comandos crean el repositorio, lo alinean con `origin/main` sin borrar los archivos locales y crean la rama nueva:

```powershell
cd C:\Users\user\Downloads\config-repo-main

git init
git remote add origin https://github.com/scarita-dev/config-repo.git
git fetch origin main

# Crear directamente la rama nueva (no se crea ni se toca una rama main local)
git symbolic-ref HEAD refs/heads/lab15-observabilidad
git reset --mixed origin/main    # alinea HEAD/índice con main; NO borra archivos del disco

# Agregar solo los cambios del laboratorio y sus evidencias
git add "*.yml" pom.xml .gitignore categoria-service cliente-service config-server eureka-server gateway-server pedido-service producto-service "evidencias lab15"

git commit -m "Lab15: observabilidad con Actuator, Micrometer y Prometheus"

# Sube únicamente la rama nueva; main no se modifica
git push -u origin lab15-observabilidad
```

Si el repositorio ya está clonado y con `origin` configurado, usar únicamente:

```powershell
git checkout main
git pull origin main
git checkout -b lab15-observabilidad
git add "*.yml" pom.xml .gitignore categoria-service cliente-service config-server eureka-server gateway-server pedido-service producto-service "evidencias lab15"
git commit -m "Lab15: observabilidad con Actuator, Micrometer y Prometheus"
git push -u origin lab15-observabilidad
```

---

**Autor:** Sofia Carita  
**Curso:** Desarrollo de Aplicaciones Web  
**Laboratorio:** 15 - Observabilidad
