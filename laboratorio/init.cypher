// Dataset educativo de la charla «Graph Data Science con Neo4j GDS».
// Coordenadas reales; km = línea recta × 1,2; minutos y costes inventados por tipo de vía.
// TransRuta es el cliente de Pulso. La flota se simula: no hay datos reales.
// Generado por scripts/gds-materials.ts: no edites a mano.

CREATE CONSTRAINT city_id IF NOT EXISTS FOR (c:City) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT hub_id IF NOT EXISTS FOR (h:Hub) REQUIRE h.id IS UNIQUE;
CREATE CONSTRAINT truck_id IF NOT EXISTS FOR (t:Truck) REQUIRE t.id IS UNIQUE;
CREATE CONSTRAINT customer_id IF NOT EXISTS FOR (c:Customer) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT product_id IF NOT EXISTS FOR (p:Product) REQUIRE p.id IS UNIQUE;
CREATE CONSTRAINT trip_id IF NOT EXISTS FOR (t:Trip) REQUIRE t.id IS UNIQUE;

UNWIND [
  {id: 'MAD', name: 'Madrid', latitude: 40.4168, longitude: -3.7038},
  {id: 'BCN', name: 'Barcelona', latitude: 41.3874, longitude: 2.1686},
  {id: 'VLC', name: 'Valencia', latitude: 39.4699, longitude: -0.3763},
  {id: 'SVQ', name: 'Sevilla', latitude: 37.3891, longitude: -5.9845},
  {id: 'ZAZ', name: 'Zaragoza', latitude: 41.6488, longitude: -0.8891},
  {id: 'AGP', name: 'Málaga', latitude: 36.7213, longitude: -4.4214},
  {id: 'MUR', name: 'Murcia', latitude: 37.9922, longitude: -1.1307},
  {id: 'BIO', name: 'Bilbao', latitude: 43.263, longitude: -2.935},
  {id: 'VLL', name: 'Valladolid', latitude: 41.6523, longitude: -4.7245},
  {id: 'VGO', name: 'Vigo', latitude: 42.2406, longitude: -8.7207},
  {id: 'LCG', name: 'A Coruña', latitude: 43.3623, longitude: -8.4115},
  {id: 'GIJ', name: 'Gijón', latitude: 43.5322, longitude: -5.6611},
  {id: 'GRX', name: 'Granada', latitude: 37.1773, longitude: -3.5986},
  {id: 'ALC', name: 'Alicante', latitude: 38.3452, longitude: -0.481},
  {id: 'ODB', name: 'Córdoba', latitude: 37.8882, longitude: -4.7794},
  {id: 'BJZ', name: 'Badajoz', latitude: 38.8794, longitude: -6.9707},
  {id: 'SLM', name: 'Salamanca', latitude: 40.9701, longitude: -5.6635},
  {id: 'BUR', name: 'Burgos', latitude: 42.3439, longitude: -3.6969},
  {id: 'PNA', name: 'Pamplona', latitude: 42.8125, longitude: -1.6458},
  {id: 'TGN', name: 'Tarragona', latitude: 41.1189, longitude: 1.2445},
  {id: 'ABC', name: 'Albacete', latitude: 38.9943, longitude: -1.8585},
  {id: 'LEN', name: 'León', latitude: 42.5987, longitude: -5.5671},
  {id: 'LLE', name: 'Lleida', latitude: 41.6176, longitude: 0.62},
  {id: 'TOL', name: 'Toledo', latitude: 39.8628, longitude: -4.0273},
  {id: 'LGR', name: 'Logroño', latitude: 42.4627, longitude: -2.445},
  {id: 'SDR', name: 'Santander', latitude: 43.4623, longitude: -3.8099},
  {id: 'OUR', name: 'Ourense', latitude: 42.3358, longitude: -7.8639},
  {id: 'CAC', name: 'Cáceres', latitude: 39.4753, longitude: -6.3724},
  {id: 'JAE', name: 'Jaén', latitude: 37.7796, longitude: -3.7849},
  {id: 'LEI', name: 'Almería', latitude: 36.834, longitude: -2.4637},
  {id: 'HUV', name: 'Huelva', latitude: 37.2614, longitude: -6.9447},
  {id: 'XRY', name: 'Jerez', latitude: 36.685, longitude: -6.1261},
  {id: 'CDT', name: 'Castellón', latitude: 39.9864, longitude: -0.0513},
  {id: 'TER', name: 'Teruel', latitude: 40.3456, longitude: -1.1065},
  {id: 'CUE', name: 'Cuenca', latitude: 40.0704, longitude: -2.1374},
  {id: 'SOR', name: 'Soria', latitude: 41.7636, longitude: -2.4649},
  {id: 'GRO', name: 'Girona', latitude: 41.9794, longitude: 2.8214},
  {id: 'BEN', name: 'Benavente', latitude: 42.0028, longitude: -5.6783}
] AS row
MERGE (c:City {id: row.id})
SET c.name = row.name, c.latitude = row.latitude, c.longitude = row.longitude;

UNWIND [
  {id: 'MAD-TOL', s: 'MAD', t: 'TOL', kind: 'autovia', km: 81, minutes: 54, cost: 81, nm: 43.7, affinity: 1.235},
  {id: 'MAD-ZAZ', s: 'MAD', t: 'ZAZ', kind: 'autovia', km: 328, minutes: 219, cost: 328, nm: 177.1, affinity: 0.305},
  {id: 'MAD-BUR', s: 'MAD', t: 'BUR', kind: 'autovia', km: 257, minutes: 171, cost: 257, nm: 138.8, affinity: 0.389},
  {id: 'MAD-VLL', s: 'MAD', t: 'VLL', kind: 'autovia', km: 194, minutes: 129, cost: 194, nm: 104.8, affinity: 0.515},
  {id: 'MAD-SLM', s: 'MAD', t: 'SLM', kind: 'autovia', km: 212, minutes: 141, cost: 212, nm: 114.5, affinity: 0.472},
  {id: 'MAD-CUE', s: 'MAD', t: 'CUE', kind: 'autovia', km: 166, minutes: 111, cost: 166, nm: 89.6, affinity: 0.602},
  {id: 'MAD-ABC', s: 'MAD', t: 'ABC', kind: 'autovia', km: 268, minutes: 179, cost: 268, nm: 144.7, affinity: 0.373},
  {id: 'MAD-ODB', s: 'MAD', t: 'ODB', kind: 'autovia', km: 355, minutes: 237, cost: 355, nm: 191.7, affinity: 0.282},
  {id: 'MAD-JAE', s: 'MAD', t: 'JAE', kind: 'autovia', km: 352, minutes: 235, cost: 352, nm: 190.1, affinity: 0.284},
  {id: 'MAD-CAC', s: 'MAD', t: 'CAC', kind: 'autovia', km: 300, minutes: 200, cost: 300, nm: 162, affinity: 0.333},
  {id: 'MAD-SOR', s: 'MAD', t: 'SOR', kind: 'nacional', km: 219, minutes: 188, cost: 241, nm: 118.3, affinity: 0.457},
  {id: 'TOL-CAC', s: 'TOL', t: 'CAC', kind: 'nacional', km: 246, minutes: 211, cost: 271, nm: 132.8, affinity: 0.407},
  {id: 'BCN-GRO', s: 'BCN', t: 'GRO', kind: 'autovia', km: 102, minutes: 68, cost: 102, nm: 55.1, affinity: 0.98},
  {id: 'BCN-TGN', s: 'BCN', t: 'TGN', kind: 'autovia', km: 99, minutes: 66, cost: 99, nm: 53.5, affinity: 1.01},
  {id: 'BCN-LLE', s: 'BCN', t: 'LLE', kind: 'autovia', km: 158, minutes: 105, cost: 158, nm: 85.3, affinity: 0.633},
  {id: 'TGN-LLE', s: 'TGN', t: 'LLE', kind: 'autovia', km: 91, minutes: 61, cost: 91, nm: 49.1, affinity: 1.099},
  {id: 'LLE-ZAZ', s: 'LLE', t: 'ZAZ', kind: 'autovia', km: 151, minutes: 101, cost: 151, nm: 81.5, affinity: 0.662},
  {id: 'TGN-CDT', s: 'TGN', t: 'CDT', kind: 'autovia', km: 200, minutes: 133, cost: 200, nm: 108, affinity: 0.5},
  {id: 'CDT-VLC', s: 'CDT', t: 'VLC', kind: 'autovia', km: 77, minutes: 51, cost: 77, nm: 41.6, affinity: 1.299},
  {id: 'VLC-ALC', s: 'VLC', t: 'ALC', kind: 'autovia', km: 150, minutes: 100, cost: 150, nm: 81, affinity: 0.667},
  {id: 'VLC-ABC', s: 'VLC', t: 'ABC', kind: 'autovia', km: 166, minutes: 111, cost: 166, nm: 89.6, affinity: 0.602},
  {id: 'VLC-CUE', s: 'VLC', t: 'CUE', kind: 'autovia', km: 198, minutes: 132, cost: 198, nm: 106.9, affinity: 0.505},
  {id: 'VLC-TER', s: 'VLC', t: 'TER', kind: 'autovia', km: 139, minutes: 93, cost: 139, nm: 75.1, affinity: 0.719},
  {id: 'TER-ZAZ', s: 'TER', t: 'ZAZ', kind: 'autovia', km: 175, minutes: 117, cost: 175, nm: 94.5, affinity: 0.571},
  {id: 'TER-CUE', s: 'TER', t: 'CUE', kind: 'puerto', km: 111, minutes: 121, cost: 150, nm: 59.9, affinity: 0.901},
  {id: 'ALC-MUR', s: 'ALC', t: 'MUR', kind: 'autovia', km: 83, minutes: 55, cost: 83, nm: 44.8, affinity: 1.205},
  {id: 'ABC-MUR', s: 'ABC', t: 'MUR', kind: 'autovia', km: 154, minutes: 103, cost: 154, nm: 83.2, affinity: 0.649},
  {id: 'ABC-JAE', s: 'ABC', t: 'JAE', kind: 'nacional', km: 259, minutes: 222, cost: 285, nm: 139.8, affinity: 0.386},
  {id: 'MUR-LEI', s: 'MUR', t: 'LEI', kind: 'autovia', km: 209, minutes: 139, cost: 209, nm: 112.9, affinity: 0.478},
  {id: 'LEI-GRX', s: 'LEI', t: 'GRX', kind: 'autovia', km: 129, minutes: 86, cost: 129, nm: 69.7, affinity: 0.775},
  {id: 'GRX-AGP', s: 'GRX', t: 'AGP', kind: 'autovia', km: 107, minutes: 71, cost: 107, nm: 57.8, affinity: 0.935},
  {id: 'GRX-JAE', s: 'GRX', t: 'JAE', kind: 'autovia', km: 83, minutes: 55, cost: 83, nm: 44.8, affinity: 1.205},
  {id: 'JAE-ODB', s: 'JAE', t: 'ODB', kind: 'autovia', km: 106, minutes: 71, cost: 106, nm: 57.2, affinity: 0.943},
  {id: 'AGP-SVQ', s: 'AGP', t: 'SVQ', kind: 'autovia', km: 189, minutes: 126, cost: 189, nm: 102.1, affinity: 0.529},
  {id: 'AGP-ODB', s: 'AGP', t: 'ODB', kind: 'autovia', km: 160, minutes: 107, cost: 160, nm: 86.4, affinity: 0.625},
  {id: 'AGP-XRY', s: 'AGP', t: 'XRY', kind: 'nacional', km: 182, minutes: 156, cost: 200, nm: 98.3, affinity: 0.549},
  {id: 'ODB-SVQ', s: 'ODB', t: 'SVQ', kind: 'autovia', km: 144, minutes: 96, cost: 144, nm: 77.8, affinity: 0.694},
  {id: 'SVQ-HUV', s: 'SVQ', t: 'HUV', kind: 'autovia', km: 103, minutes: 69, cost: 103, nm: 55.6, affinity: 0.971},
  {id: 'SVQ-XRY', s: 'SVQ', t: 'XRY', kind: 'autovia', km: 95, minutes: 63, cost: 95, nm: 51.3, affinity: 1.053},
  {id: 'SVQ-BJZ', s: 'SVQ', t: 'BJZ', kind: 'autovia', km: 224, minutes: 149, cost: 224, nm: 121, affinity: 0.446},
  {id: 'HUV-BJZ', s: 'HUV', t: 'BJZ', kind: 'nacional', km: 216, minutes: 185, cost: 238, nm: 116.6, affinity: 0.463},
  {id: 'BJZ-CAC', s: 'BJZ', t: 'CAC', kind: 'autovia', km: 101, minutes: 67, cost: 101, nm: 54.5, affinity: 0.99},
  {id: 'CAC-SLM', s: 'CAC', t: 'SLM', kind: 'autovia', km: 212, minutes: 141, cost: 212, nm: 114.5, affinity: 0.472},
  {id: 'SLM-VLL', s: 'SLM', t: 'VLL', kind: 'autovia', km: 131, minutes: 87, cost: 131, nm: 70.7, affinity: 0.763},
  {id: 'SLM-BEN', s: 'SLM', t: 'BEN', kind: 'nacional', km: 138, minutes: 118, cost: 152, nm: 74.5, affinity: 0.725},
  {id: 'VLL-BEN', s: 'VLL', t: 'BEN', kind: 'autovia', km: 106, minutes: 71, cost: 106, nm: 57.2, affinity: 0.943},
  {id: 'VLL-BUR', s: 'VLL', t: 'BUR', kind: 'autovia', km: 137, minutes: 91, cost: 137, nm: 74, affinity: 0.73},
  {id: 'VLL-LEN', s: 'VLL', t: 'LEN', kind: 'autovia', km: 151, minutes: 101, cost: 151, nm: 81.5, affinity: 0.662},
  {id: 'LEN-BEN', s: 'LEN', t: 'BEN', kind: 'autovia', km: 80, minutes: 53, cost: 80, nm: 43.2, affinity: 1.25},
  {id: 'LEN-GIJ', s: 'LEN', t: 'GIJ', kind: 'puerto', km: 125, minutes: 136, cost: 169, nm: 67.5, affinity: 0.8},
  {id: 'LEN-LCG', s: 'LEN', t: 'LCG', kind: 'autovia', km: 296, minutes: 197, cost: 296, nm: 159.8, affinity: 0.338},
  {id: 'BEN-OUR', s: 'BEN', t: 'OUR', kind: 'autovia', km: 221, minutes: 147, cost: 221, nm: 119.3, affinity: 0.452},
  {id: 'OUR-VGO', s: 'OUR', t: 'VGO', kind: 'autovia', km: 86, minutes: 57, cost: 86, nm: 46.4, affinity: 1.163},
  {id: 'OUR-LCG', s: 'OUR', t: 'LCG', kind: 'nacional', km: 147, minutes: 126, cost: 162, nm: 79.4, affinity: 0.68},
  {id: 'VGO-LCG', s: 'VGO', t: 'LCG', kind: 'autovia', km: 153, minutes: 102, cost: 153, nm: 82.6, affinity: 0.654},
  {id: 'LCG-GIJ', s: 'LCG', t: 'GIJ', kind: 'nacional', km: 267, minutes: 229, cost: 294, nm: 144.2, affinity: 0.375},
  {id: 'GIJ-SDR', s: 'GIJ', t: 'SDR', kind: 'autovia', km: 179, minutes: 119, cost: 179, nm: 96.7, affinity: 0.559},
  {id: 'SDR-BIO', s: 'SDR', t: 'BIO', kind: 'autovia', km: 89, minutes: 59, cost: 89, nm: 48.1, affinity: 1.124},
  {id: 'SDR-BUR', s: 'SDR', t: 'BUR', kind: 'puerto', km: 150, minutes: 164, cost: 203, nm: 81, affinity: 0.667},
  {id: 'BIO-BUR', s: 'BIO', t: 'BUR', kind: 'autovia', km: 144, minutes: 96, cost: 144, nm: 77.8, affinity: 0.694},
  {id: 'BIO-LGR', s: 'BIO', t: 'LGR', kind: 'autovia', km: 117, minutes: 78, cost: 117, nm: 63.2, affinity: 0.855},
  {id: 'BIO-PNA', s: 'BIO', t: 'PNA', kind: 'autovia', km: 139, minutes: 93, cost: 139, nm: 75.1, affinity: 0.719},
  {id: 'BUR-LGR', s: 'BUR', t: 'LGR', kind: 'autovia', km: 124, minutes: 83, cost: 124, nm: 67, affinity: 0.806},
  {id: 'LGR-PNA', s: 'LGR', t: 'PNA', kind: 'autovia', km: 91, minutes: 61, cost: 91, nm: 49.1, affinity: 1.099},
  {id: 'LGR-ZAZ', s: 'LGR', t: 'ZAZ', kind: 'autovia', km: 189, minutes: 126, cost: 189, nm: 102.1, affinity: 0.529},
  {id: 'LGR-SOR', s: 'LGR', t: 'SOR', kind: 'nacional', km: 93, minutes: 80, cost: 102, nm: 50.2, affinity: 1.075},
  {id: 'PNA-ZAZ', s: 'PNA', t: 'ZAZ', kind: 'autovia', km: 172, minutes: 115, cost: 172, nm: 92.9, affinity: 0.581},
  {id: 'SOR-ZAZ', s: 'SOR', t: 'ZAZ', kind: 'nacional', km: 158, minutes: 135, cost: 174, nm: 85.3, affinity: 0.633}
] AS row
MATCH (a:City {id: row.s}), (b:City {id: row.t})
MERGE (a)-[r:ROAD {id: row.id}]->(b)
SET r.kind = row.kind, r.km = row.km, r.minutes = row.minutes, r.cost = row.cost, r.nm = row.nm, r.affinity = row.affinity;

UNWIND [
  {id: 'H-MAD', name: 'Centro Madrid', city: 'MAD'},
  {id: 'H-ZAZ', name: 'Centro Zaragoza', city: 'ZAZ'},
  {id: 'H-VLC', name: 'Centro Valencia', city: 'VLC'},
  {id: 'H-SVQ', name: 'Centro Sevilla', city: 'SVQ'},
  {id: 'H-BCN', name: 'Centro Barcelona', city: 'BCN'}
] AS row
MATCH (c:City {id: row.city})
MERGE (h:Hub {id: row.id})
SET h.name = row.name
MERGE (h)-[:LOCATED_IN]->(c);

UNWIND [
  {id: 'T01', hub: 'H-MAD', capacity: 33, type: 'lona'},
  {id: 'T02', hub: 'H-MAD', capacity: 33, type: 'frigorifico'},
  {id: 'T03', hub: 'H-ZAZ', capacity: 33, type: 'lona'},
  {id: 'T04', hub: 'H-VLC', capacity: 26, type: 'frigorifico'},
  {id: 'T05', hub: 'H-SVQ', capacity: 33, type: 'lona'},
  {id: 'T06', hub: 'H-SVQ', capacity: 26, type: 'frigorifico'},
  {id: 'T07', hub: 'H-BCN', capacity: 33, type: 'lona'},
  {id: 'T08', hub: 'H-BCN', capacity: 33, type: 'lona'}
] AS row
MATCH (h:Hub {id: row.hub})
MERGE (t:Truck {id: row.id})
SET t.capacity = row.capacity, t.type = row.type
MERGE (t)-[:BASED_AT]->(h);

UNWIND [
  {id: 'P-FRUTA', name: 'Fruta', category: 'alimentacion'},
  {id: 'P-ACEITE', name: 'Aceite', category: 'alimentacion'},
  {id: 'P-LACTEOS', name: 'Lácteos', category: 'frio'},
  {id: 'P-CONGEL', name: 'Congelados', category: 'frio'},
  {id: 'P-MEDIC', name: 'Medicamentos', category: 'farmacia'},
  {id: 'P-VACUNAS', name: 'Vacunas', category: 'frio'},
  {id: 'P-CEMENTO', name: 'Cemento', category: 'construccion'},
  {id: 'P-ACERO', name: 'Acero', category: 'construccion'},
  {id: 'P-PIEZAS', name: 'Piezas de motor', category: 'automocion'},
  {id: 'P-NEUMAT', name: 'Neumáticos', category: 'automocion'},
  {id: 'P-MOVILES', name: 'Móviles', category: 'electronica'},
  {id: 'P-PORTAT', name: 'Portátiles', category: 'electronica'}
] AS row
MERGE (p:Product {id: row.id})
SET p.name = row.name, p.category = row.category;

UNWIND [
  {id: 'C01', name: 'Súper Norte', city: 'BIO', sector: 'supermercado', window_end: '12:30', buys: ['P-FRUTA', 'P-ACEITE', 'P-LACTEOS', 'P-CONGEL']},
  {id: 'C02', name: 'Súper Levante', city: 'VLC', sector: 'supermercado', window_end: '19:00', buys: ['P-FRUTA', 'P-ACEITE', 'P-LACTEOS']},
  {id: 'C03', name: 'Mercado Sur', city: 'AGP', sector: 'supermercado', window_end: '11:00', buys: ['P-FRUTA', 'P-ACEITE', 'P-CONGEL']},
  {id: 'C04', name: 'Ultramarinos Centro', city: 'MAD', sector: 'supermercado', window_end: '19:00', buys: ['P-FRUTA', 'P-LACTEOS', 'P-CONGEL']},
  {id: 'C05', name: 'Súper Galicia', city: 'LCG', sector: 'supermercado', window_end: '12:00', buys: ['P-ACEITE', 'P-LACTEOS', 'P-CONGEL']},
  {id: 'C06', name: 'Farmacia Ebro', city: 'ZAZ', sector: 'farmacia', window_end: '19:00', buys: ['P-MEDIC', 'P-VACUNAS']},
  {id: 'C07', name: 'Farmacia Mar', city: 'ALC', sector: 'farmacia', window_end: '09:00', buys: ['P-MEDIC', 'P-VACUNAS', 'P-LACTEOS']},
  {id: 'C08', name: 'Hospital Meseta', city: 'VLL', sector: 'farmacia', window_end: '10:00', buys: ['P-MEDIC', 'P-VACUNAS', 'P-CONGEL']},
  {id: 'C09', name: 'Botica Andaluza', city: 'SVQ', sector: 'farmacia', window_end: '19:00', buys: ['P-MEDIC']},
  {id: 'C10', name: 'Obras Cantábrico', city: 'SDR', sector: 'obra', window_end: '14:00', buys: ['P-CEMENTO', 'P-ACERO']},
  {id: 'C11', name: 'Construcciones Turia', city: 'VLC', sector: 'obra', window_end: '19:00', buys: ['P-CEMENTO', 'P-ACERO', 'P-NEUMAT']},
  {id: 'C12', name: 'Áridos del Sur', city: 'GRX', sector: 'obra', window_end: '10:00', buys: ['P-CEMENTO']},
  {id: 'C13', name: 'Estructuras Rioja', city: 'LGR', sector: 'obra', window_end: '19:00', buys: ['P-ACERO', 'P-CEMENTO']},
  {id: 'C14', name: 'Taller Bierzo', city: 'LEN', sector: 'taller', window_end: '11:00', buys: ['P-PIEZAS', 'P-NEUMAT']},
  {id: 'C15', name: 'Motor Vigo', city: 'VGO', sector: 'taller', window_end: '14:00', buys: ['P-PIEZAS', 'P-NEUMAT', 'P-ACERO']},
  {id: 'C16', name: 'Recambios Navarra', city: 'PNA', sector: 'taller', window_end: '11:00', buys: ['P-PIEZAS']},
  {id: 'C17', name: 'Neumáticos Mancha', city: 'ABC', sector: 'taller', window_end: '19:00', buys: ['P-NEUMAT', 'P-PIEZAS']},
  {id: 'C18', name: 'Electro Diagonal', city: 'BCN', sector: 'tienda', window_end: '19:00', buys: ['P-MOVILES', 'P-PORTAT']},
  {id: 'C19', name: 'Digital Murcia', city: 'MUR', sector: 'tienda', window_end: '10:30', buys: ['P-MOVILES', 'P-PORTAT', 'P-NEUMAT']},
  {id: 'C20', name: 'Tecno Gijón', city: 'GIJ', sector: 'tienda', window_end: '19:00', buys: ['P-MOVILES']},
  {id: 'C21', name: 'Bazar Córdoba', city: 'ODB', sector: 'tienda', window_end: '08:00', buys: ['P-MOVILES', 'P-PORTAT', 'P-ACEITE']},
  {id: 'C22', name: 'Gourmet Jerez', city: 'XRY', sector: 'supermercado', window_end: '08:00', buys: ['P-ACEITE', 'P-FRUTA']}
] AS row
MATCH (city:City {id: row.city})
MERGE (c:Customer {id: row.id})
SET c.name = row.name, c.sector = row.sector, c.window_end = localtime(row.window_end)
MERGE (c)-[:LOCATED_IN]->(city)
WITH c, row
UNWIND row.buys AS pid
MATCH (p:Product {id: pid})
MERGE (c)-[:BUYS]->(p);

// Una semana de viajes. NEXT: el siguiente viaje del mismo camión. RELAY: un
// viaje de otro camión que espera su carga. slack: minutos de margen entre ambos.
UNWIND [
  {id: 'T01-1', truck: 'T01', from: 'MAD', to: 'VLL', start: '2026-12-14T06:00', end: '2026-12-14T08:09', minutes: 129},
  {id: 'T01-2', truck: 'T01', from: 'VLL', to: 'LEN', start: '2026-12-14T08:40', end: '2026-12-14T10:21', minutes: 101},
  {id: 'T01-3', truck: 'T01', from: 'LEN', to: 'MAD', start: '2026-12-18T11:00', end: '2026-12-18T14:50', minutes: 230},
  {id: 'T01-4', truck: 'T01', from: 'MAD', to: 'ABC', start: '2026-12-18T15:20', end: '2026-12-18T18:19', minutes: 179},
  {id: 'T02-1', truck: 'T02', from: 'MAD', to: 'LCG', start: '2026-12-14T04:00', end: '2026-12-14T11:07', minutes: 427},
  {id: 'T02-2', truck: 'T02', from: 'LCG', to: 'VGO', start: '2026-12-14T11:40', end: '2026-12-14T13:22', minutes: 102},
  {id: 'T02-3', truck: 'T02', from: 'VGO', to: 'MAD', start: '2026-12-16T05:00', end: '2026-12-16T11:44', minutes: 404},
  {id: 'T02-4', truck: 'T02', from: 'MAD', to: 'ZAZ', start: '2026-12-16T12:30', end: '2026-12-16T16:09', minutes: 219},
  {id: 'T03-1', truck: 'T03', from: 'ZAZ', to: 'BIO', start: '2026-12-14T08:50', end: '2026-12-14T12:14', minutes: 204},
  {id: 'T03-2', truck: 'T03', from: 'BIO', to: 'SDR', start: '2026-12-14T12:30', end: '2026-12-14T13:29', minutes: 59},
  {id: 'T03-3', truck: 'T03', from: 'SDR', to: 'ZAZ', start: '2026-12-17T06:00', end: '2026-12-17T10:23', minutes: 263},
  {id: 'T03-4', truck: 'T03', from: 'ZAZ', to: 'LGR', start: '2026-12-17T11:00', end: '2026-12-17T13:06', minutes: 126},
  {id: 'T04-1', truck: 'T04', from: 'VLC', to: 'ALC', start: '2026-12-14T07:00', end: '2026-12-14T08:40', minutes: 100},
  {id: 'T04-2', truck: 'T04', from: 'ALC', to: 'MUR', start: '2026-12-14T09:00', end: '2026-12-14T09:55', minutes: 55},
  {id: 'T04-3', truck: 'T04', from: 'MUR', to: 'VLC', start: '2026-12-15T10:20', end: '2026-12-15T12:55', minutes: 155},
  {id: 'T04-4', truck: 'T04', from: 'VLC', to: 'MAD', start: '2026-12-15T13:30', end: '2026-12-15T17:33', minutes: 243},
  {id: 'T05-1', truck: 'T05', from: 'SVQ', to: 'ODB', start: '2026-12-14T05:00', end: '2026-12-14T06:36', minutes: 96},
  {id: 'T05-2', truck: 'T05', from: 'ODB', to: 'GRX', start: '2026-12-14T07:00', end: '2026-12-14T09:06', minutes: 126},
  {id: 'T05-3', truck: 'T05', from: 'GRX', to: 'SVQ', start: '2026-12-14T09:30', end: '2026-12-14T12:47', minutes: 197},
  {id: 'T05-4', truck: 'T05', from: 'SVQ', to: 'MAD', start: '2026-12-16T06:00', end: '2026-12-16T11:33', minutes: 333},
  {id: 'T06-1', truck: 'T06', from: 'SVQ', to: 'XRY', start: '2026-12-14T06:00', end: '2026-12-14T07:03', minutes: 63},
  {id: 'T06-2', truck: 'T06', from: 'XRY', to: 'AGP', start: '2026-12-14T07:30', end: '2026-12-14T10:06', minutes: 156},
  {id: 'T06-3', truck: 'T06', from: 'AGP', to: 'SVQ', start: '2026-12-14T10:30', end: '2026-12-14T12:36', minutes: 126},
  {id: 'T06-4', truck: 'T06', from: 'SVQ', to: 'MAD', start: '2026-12-18T07:00', end: '2026-12-18T12:33', minutes: 333},
  {id: 'T07-1', truck: 'T07', from: 'BCN', to: 'ZAZ', start: '2026-12-14T05:00', end: '2026-12-14T08:26', minutes: 206},
  {id: 'T07-2', truck: 'T07', from: 'ZAZ', to: 'PNA', start: '2026-12-14T08:45', end: '2026-12-14T10:40', minutes: 115},
  {id: 'T07-3', truck: 'T07', from: 'PNA', to: 'ZAZ', start: '2026-12-14T10:55', end: '2026-12-14T12:50', minutes: 115},
  {id: 'T07-4', truck: 'T07', from: 'ZAZ', to: 'BCN', start: '2026-12-14T13:00', end: '2026-12-14T16:26', minutes: 206},
  {id: 'T08-1', truck: 'T08', from: 'BCN', to: 'VLC', start: '2026-12-15T06:00', end: '2026-12-15T10:10', minutes: 250},
  {id: 'T08-2', truck: 'T08', from: 'VLC', to: 'BCN', start: '2026-12-15T10:40', end: '2026-12-15T14:50', minutes: 250},
  {id: 'T08-3', truck: 'T08', from: 'BCN', to: 'ZAZ', start: '2026-12-17T05:00', end: '2026-12-17T08:26', minutes: 206},
  {id: 'T08-4', truck: 'T08', from: 'ZAZ', to: 'SOR', start: '2026-12-17T09:00', end: '2026-12-17T11:15', minutes: 135}
] AS row
MATCH (truck:Truck {id: row.truck}), (a:City {id: row.from}), (b:City {id: row.to})
MERGE (t:Trip {id: row.id})
SET t.start = localdatetime(row.start), t.end = localdatetime(row.end), t.minutes = row.minutes
MERGE (truck)-[:DRIVES]->(t)
MERGE (t)-[:FROM]->(a)
MERGE (t)-[:TO]->(b);

UNWIND [
  {trip: 'T01-1', customer: 'C08'},
  {trip: 'T01-2', customer: 'C14'},
  {trip: 'T01-4', customer: 'C17'},
  {trip: 'T02-1', customer: 'C05'},
  {trip: 'T02-2', customer: 'C15'},
  {trip: 'T02-4', customer: 'C06'},
  {trip: 'T03-1', customer: 'C01'},
  {trip: 'T03-2', customer: 'C10'},
  {trip: 'T03-4', customer: 'C13'},
  {trip: 'T04-1', customer: 'C07'},
  {trip: 'T04-2', customer: 'C19'},
  {trip: 'T04-4', customer: 'C04'},
  {trip: 'T05-1', customer: 'C21'},
  {trip: 'T05-2', customer: 'C12'},
  {trip: 'T06-1', customer: 'C22'},
  {trip: 'T06-2', customer: 'C03'},
  {trip: 'T06-3', customer: 'C09'},
  {trip: 'T07-2', customer: 'C16'},
  {trip: 'T07-4', customer: 'C18'},
  {trip: 'T08-1', customer: 'C11'}
] AS row
MATCH (t:Trip {id: row.trip}), (c:Customer {id: row.customer})
MERGE (t)-[:DELIVERS]->(c);

UNWIND [
  {from: 'T01-1', to: 'T01-2', kind: 'NEXT', slack: 31},
  {from: 'T01-2', to: 'T01-3', kind: 'NEXT', slack: 5799},
  {from: 'T01-3', to: 'T01-4', kind: 'NEXT', slack: 30},
  {from: 'T02-1', to: 'T02-2', kind: 'NEXT', slack: 33},
  {from: 'T02-2', to: 'T02-3', kind: 'NEXT', slack: 2378},
  {from: 'T02-3', to: 'T02-4', kind: 'NEXT', slack: 46},
  {from: 'T03-1', to: 'T03-2', kind: 'NEXT', slack: 16},
  {from: 'T03-2', to: 'T03-3', kind: 'NEXT', slack: 3871},
  {from: 'T03-3', to: 'T03-4', kind: 'NEXT', slack: 37},
  {from: 'T04-1', to: 'T04-2', kind: 'NEXT', slack: 20},
  {from: 'T04-2', to: 'T04-3', kind: 'NEXT', slack: 1465},
  {from: 'T04-3', to: 'T04-4', kind: 'NEXT', slack: 35},
  {from: 'T05-1', to: 'T05-2', kind: 'NEXT', slack: 24},
  {from: 'T05-2', to: 'T05-3', kind: 'NEXT', slack: 24},
  {from: 'T05-3', to: 'T05-4', kind: 'NEXT', slack: 2473},
  {from: 'T06-1', to: 'T06-2', kind: 'NEXT', slack: 27},
  {from: 'T06-2', to: 'T06-3', kind: 'NEXT', slack: 24},
  {from: 'T06-3', to: 'T06-4', kind: 'NEXT', slack: 5424},
  {from: 'T07-1', to: 'T07-2', kind: 'NEXT', slack: 19},
  {from: 'T07-2', to: 'T07-3', kind: 'NEXT', slack: 15},
  {from: 'T07-3', to: 'T07-4', kind: 'NEXT', slack: 10},
  {from: 'T08-1', to: 'T08-2', kind: 'NEXT', slack: 30},
  {from: 'T08-2', to: 'T08-3', kind: 'NEXT', slack: 2290},
  {from: 'T08-3', to: 'T08-4', kind: 'NEXT', slack: 34}
] AS row
MATCH (a:Trip {id: row.from}), (b:Trip {id: row.to})
MERGE (a)-[r:NEXT]->(b)
SET r.slack = row.slack;

UNWIND [
  {from: 'T07-1', to: 'T03-1', kind: 'RELAY', slack: 24},
  {from: 'T08-1', to: 'T04-4', kind: 'RELAY', slack: 200},
  {from: 'T05-4', to: 'T02-4', kind: 'RELAY', slack: 57},
  {from: 'T08-3', to: 'T03-4', kind: 'RELAY', slack: 154}
] AS row
MATCH (a:Trip {id: row.from}), (b:Trip {id: row.to})
MERGE (a)-[r:RELAY]->(b)
SET r.slack = row.slack;
