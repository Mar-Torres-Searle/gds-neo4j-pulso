# Neo4j GDS para la charla de Graph Data Science

**Neo4j 5.26.34 Community + Graph Data Science 2.13.15**, con el dataset de la charla.

## El laboratorio en tu ordenador (sin conexión)

Hace falta Docker con unos 2 GB de memoria libres. Todo se ejecuta dentro de la carpeta de los materiales.

**Antes de la clase, con internet** (una sola vez): descarga la imagen de Neo4j y el plugin de GDS (unos 63 MB) en `plugins/`.

```
powershell -ExecutionPolicy Bypass -File preparar.ps1
```

En macOS o Linux: `sh preparar.sh`.

**En la clase, sin red:**

1. Arranca Neo4j:

   ```
   docker compose up -d
   ```
2. Abre Neo4j Browser en <http://localhost:7474>. Usuario `neo4j`, contraseña `laboratorio`.
3. Carga el dataset:

   ```
   docker compose exec neo4j cypher-shell -u neo4j -p laboratorio -f /materiales/init.cypher
   ```
4. En Neo4j Browser, `CALL gds.version()` debe responder `2.13.15`.
5. Sigue `consultas-gds.cypher` bloque a bloque, como indican las diapositivas.

Si algo falla:

- **`gds` no existe**: falta el jar en `plugins/`. Ejecuta el script de preparación y después `docker compose restart`.
- **El puerto 7474 o 7687 está ocupado**: crea un fichero `.env` con `NEO4J_HTTP_PORT=7475` y `NEO4J_BOLT_PORT=7688`, y abre el puerto 7475.
- **Faltan proyecciones**: `docker compose exec neo4j cypher-shell -u neo4j -p laboratorio -f /materiales/projections.cypher`.

La contraseña `laboratorio` es sólo para este ejercicio: Neo4j escucha únicamente en tu ordenador (`127.0.0.1`).

## El dataset

Es un **ejemplo educativo**, no datos del proyecto real de camiones:

- **Ciudades**: coordenadas reales.
- **Carreteras**: `km` es la distancia en línea recta × 1,2, una aproximación, no kilómetros de carretera reales. `minutes` y `cost` (€) dependen del tipo de vía (`autovia`, `nacional`, `puerto`). `nm` son los mismos km en millas náuticas, que es lo que pide A* en GDS. `affinity` (100/km) es el peso para Louvain.
- **TransRuta**: el cliente de Pulso (110 cabezas tractoras y 70 remolques frigoríficos; fruta y verdura del Levante hacia Europa). La flota se simula y no hay datos reales. El laboratorio es una muestra reducida de su red, con 5 centros, 8 camiones, 12 productos y 22 clientes.

| Nodo | Relación |
|---|---|
| `City {id, name, latitude, longitude}` | `(City)-[:ROAD {km, minutes, cost, nm, affinity, kind}]->(City)` |
| `Hub {id, name}` | `(Hub)-[:LOCATED_IN]->(City)` |
| `Truck {id, capacity, type}` | `(Truck)-[:BASED_AT]->(Hub)` |
| `Customer {id, name, sector}` | `(Customer)-[:LOCATED_IN]->(City)`, `(Customer)-[:BUYS]->(Product)` |
| `Product {id, name, category}` | |
| `Trip {id, start, end, minutes}` | `(Truck)-[:DRIVES]->(Trip)`, `(Trip)-[:FROM|TO]->(City)`, `(Trip)-[:DELIVERS]->(Customer {window_end})`, `(Trip)-[:NEXT|RELAY {slack}]->(Trip)` |

**Datos frente a proyecciones.** Lo de arriba se guarda en la base (disco). Las proyecciones son copias en memoria que GDS crea para analizar:

- `roads`: `City` + `ROAD`, sin sentido, con pesos.
- `purchases`: `Customer` + `Product` + `BUYS`, bipartito.
- `trips`: `Trip` con `NEXT` y `RELAY` al revés, para ver qué viajes arrastran a otros.

Los viajes son una semana inventada (14 a 18 de diciembre de 2026): `NEXT` es el siguiente viaje del mismo camión, `RELAY` un viaje de otro camión que espera su carga y `slack` los minutos de margen entre ambos.

Si Neo4j se reinicia, las proyecciones desaparecen: se vuelven a crear con `projections.cypher` o desde el panel («Preparar proyecciones»).

Todo se genera desde `src/presentations/neo4j-gds/data/network.ts` con `npm run gds:materials`. No edites los `.cypher` a mano.

## Versiones y licencias

- Versiones fijas: imagen `neo4j:5.26.34-community` y plugin GDS `2.13.15`. La [tabla oficial](https://neo4j.com/docs/graph-data-science/current/installation/supported-neo4j-versions/) empareja Neo4j 5.26 con GDS 2.13, y el [índice de versiones](https://graphdatascience.ninja/versions.json) la 5.26.34 con la 2.13.15.
- El plugin se monta desde `plugins/`: no se usa `NEO4J_PLUGINS`, que lo descarga al arrancar y sin red falla.
- **Neo4j Community** se publica bajo GPLv3 y **GDS Community** también es gratuita y de código abierto. La edición Enterprise de GDS (más hilos, catálogo de modelos) no hace falta para esta charla.
- Con la edición Community todos los algoritmos de la charla están disponibles:
  - `shortestPath.dijkstra`, `astar` y `yens`
  - `degree`, `pageRank` y `betweenness`
  - `louvain` y `labelPropagation`
  - `nodeSimilarity`
  - `fastRP`
- **Límite de Community**: no hay roles ni usuarios con permisos finos. El mínimo privilegio se consigue de otra forma (ver Seguridad).

## Recursos

El dataset es diminuto (38 ciudades, 68 carreteras, unos 85 nodos en total). La memoria de una proyección se puede estimar con `CALL gds.graph.project.estimate(...)`, y aquí es despreciable.

El contenedor está limitado a **2 GB de RAM y 1,5 CPU** (`mem_limit`, `cpus`): 1 GB de heap y 256 MB de page cache. Antes de desplegar en el VPS conviene comprobar:

```powershell
ssh usuario@vps "free -h; nproc; df -h /; docker ps --format '{{.Names}} {{.Ports}}'"
```

Hacen falta unos 2,5 GB libres y que los puertos 7474 y 7687 estén libres en `127.0.0.1`, o cambiarlos con `NEO4J_HTTP_PORT` y `NEO4J_BOLT_PORT`. Si el VPS ya usa los puertos 80 y 443, no arranques el perfil `proxy`: añade la regla del `Caddyfile` a su proxy.

## Servidor para las diapositivas (VPS, Azure o AWS)

Las diapositivas pueden consultar un Neo4j en un servidor. Usa `docker-compose.servidor.yml`; en los comandos siguientes añade `-f docker-compose.servidor.yml` después de `docker compose`. Antes, ejecuta `preparar.sh` en el servidor para tener el plugin.

1. Prepara el fichero de entorno con `cp .env.example .env` y rellena `NEO4J_PASSWORD` (larga y única) y `GDS_DOMAIN`.
2. Arranca el contenedor:

   ```
   docker compose up -d
   ```

   La primera vez descarga la imagen si `preparar.sh` no lo había hecho ya.
3. Carga los datos:

   ```
   docker compose exec neo4j cypher-shell -u neo4j -p "$NEO4J_PASSWORD" -f /seed/init.cypher
   ```
4. Crea las proyecciones:

   ```
   docker compose exec neo4j cypher-shell -u neo4j -p "$NEO4J_PASSWORD" -f /seed/projections.cypher
   ```
5. Pon la base en sólo lectura: en `.env` añade `NEO4J_READ_ONLY_DBS=neo4j`, ejecuta `docker compose up -d` y repite el paso 4. Las proyecciones sólo leen, así que funcionan sobre una base en sólo lectura. **Pendiente de comprobar en el primer despliegue.**
6. Publica la Query API por TLS:

   ```
   docker compose --profile proxy up -d
   ```

   O añade la regla al proxy que ya tenga el VPS.
7. Conecta el Worker. Lo más cómodo es el panel: pestaña **Neo4j GDS** en `/admin` (sólo cuentas master), ver «En Azure, AWS o Neo4j Aura» más abajo. Si prefieres secretos del Worker, cada comando pide el valor; no lo pongas en la línea de comandos:

   ```
   npx wrangler secret put NEO4J_URL
   ```

   El valor es `https://GDS_DOMAIN`.

   ```
   npx wrangler secret put NEO4J_USER
   ```

   ```
   npx wrangler secret put NEO4J_PASSWORD
   ```
8. Comprueba que todo responde: abre la diapositiva «Proyecciones en memoria» y pulsa Ejecutar. Deben salir `roads`, `purchases` y `trips`.

Para volver a empezar, ejecuta `reset.cypher`, después `init.cypher` y después `projections.cypher`.

## En Azure, AWS o Neo4j Aura

El Worker habla con Neo4j por la Query API (`POST https://…/db/<base>/query/v2`), así que vale cualquier Neo4j 5 con GDS que la publique por https. Dónde está se decide en el panel, sin desplegar nada:

1. Entra en `/admin` con una cuenta master y abre la pestaña **Neo4j GDS**.
2. Elige dónde está, pega la dirección, el usuario, la contraseña y el nombre de la base (normalmente `neo4j`).
3. **Probar conexión** ejecuta `RETURN gds.version()` y `gds.graph.list()`: dice si conecta, qué versión de GDS tiene y qué proyecciones existen (`roads`, `purchases`, `trips`).
4. **Guardar y usar**: desde ese momento las consultas en vivo van ahí. Tiene prioridad sobre los secretos `NEO4J_*`; **Borrar conexión** vuelve a ellos (o a los resultados precalculados si no hay secretos).

La contraseña se guarda en el Durable Object `Registry` (cifrado en reposo por Cloudflare) y el panel nunca la devuelve: para cambiar sólo la dirección o el usuario hay que escribirla otra vez. Los participantes no ven nada de esto. El panel sólo acepta `https` (o `http` a `localhost` para probar en el portátil), no admite usuario y contraseña dentro de la dirección y el Worker no sigue redirecciones con las credenciales. Los resultados en caché van separados por base de datos, así que al cambiar de servidor nadie recibe resultados del anterior.

**Neo4j Aura** (gestionado; se elige la nube y la región al crear la instancia: AWS, Azure o Google Cloud):
- Necesita una instancia con Graph Data Science. «Probar conexión» lo confirma.
- La dirección es la «Connection URI» de la consola, `neo4j+s://xxxx.databases.neo4j.io`. El panel la convierte en `https://xxxx.databases.neo4j.io`.
- Carga los datos y las proyecciones pegando `init.cypher` y `projections.cypher` en la consola de consultas de Aura.
- Las proyecciones viven en memoria: si la instancia se pausa o se reinicia, hay que volver a crearlas.
- Si el plan permite roles, crea un usuario sólo para la charla con permisos de lectura y usa ese en el panel.

**Neo4j Sandbox** (gratis, caduca a los pocos días):
- En «Connection details» copia la Bolt URL con nombre, `bolt+s://xxxx.neo4jsandbox.com:7687`. El panel la convierte en `https://xxxx.neo4jsandbox.com`. La que lleva una IP no sirve: Cloudflare no deja conectar a IPs.
- Elige un proyecto con Graph Data Science y carga `init.cypher` y `projections.cypher` desde su Neo4j Browser.
- Si la sandbox tiene una versión de Neo4j sin la Query API nueva, el Worker usa la API transaccional (`/db/neo4j/tx/commit`) en modo lectura, sin tocar nada.

**Una máquina virtual en Azure o en AWS** (EC2 o Lightsail) con `docker-compose.servidor.yml`:
- Linux con 2 vCPU y 4 GB de RAM basta para este dataset.
- Abre sólo los puertos 80 y 443 (grupo de seguridad de red en Azure, *security group* en AWS). Los puertos 7474 y 7687 quedan ligados a `127.0.0.1` y no se publican.
- Apunta un dominio a la IP pública y ponlo en `GDS_DOMAIN`. Sigue los pasos 1 a 6 de «Servidor para las diapositivas»: el perfil `proxy` arranca Caddy, que saca el certificado https solo.
- En el panel elige «Máquina virtual en Azure» o «… en AWS» y pon `https://` más el dominio.

## Seguridad

- **Credenciales**: los participantes nunca las ven. Sólo las tiene el Worker, como secretos o como la conexión guardada en el panel (que nunca las devuelve).
- **Sin Cypher libre**: el navegador nunca envía Cypher. Elige una plantilla de `src/lib/db/gds-queries.ts` y sus parámetros:
  - Las ciudades se comprueban contra la lista del dataset.
  - Los enumerados contra sus opciones.
  - Los números se acotan.

  Cada plantilla llama a un procedimiento GDS en modo `stream` sobre una proyección ya creada: no escribe en la base ni modifica proyecciones.
- **Capas de defensa**:
  - La base está en sólo lectura.
  - `accessMode: READ` en cada petición.
  - Allowlist de procedimientos `gds.*`.
  - `db.transaction.timeout=10s` y límite de memoria por transacción.
  - El proxy publica sólo `POST /db/neo4j/query/v2`, con cuerpo de 64 KB como máximo.
  - Puertos ligados a `127.0.0.1`.
- **En el Worker**:
  - Caché por plantilla y parámetros.
  - Como mucho 2 consultas a la vez contra Neo4j.
  - Límite por persona y minuto.
  - Respuestas recortadas.

  Si 60 personas pulsan Ejecutar a la vez con los mismos parámetros, Neo4j recibe una consulta.

## Si Neo4j no está disponible

Las diapositivas muestran resultados **precalculados** con este mismo dataset en Neo4j real, etiquetados «Precalculado en Neo4j GDS». Para regenerarlos:

```
npm run gds:precompute
```

Necesita `NEO4J_URL`, `NEO4J_USER` y `NEO4J_PASSWORD` en el entorno o en `.dev.vars`. Mientras no exista ese fichero, la charla usa las versiones locales de los algoritmos, etiquetadas «Simulación local (no es GDS)».
