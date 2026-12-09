# Antes de la clase, con conexión: descarga la imagen de Neo4j y el plugin de
# GDS en .\plugins. Después el laboratorio funciona sin red.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$Image = 'neo4j:5.26.34-community'
$Jar = 'neo4j-graph-data-science-2.13.15.jar'
$Sha256 = '30E5E573425E6884BB84B34222ADD22BDA3B3FF5F821778619E21A5D24DBB3F4'

docker pull $Image
if ($LASTEXITCODE -ne 0) { throw "No se pudo descargar $Image" }
New-Item -ItemType Directory -Force plugins | Out-Null
$Path = Join-Path plugins $Jar
if (-not (Test-Path $Path)) {
  Write-Host "Descargando $Jar (unos 63 MB)..."
  Invoke-WebRequest -UseBasicParsing -Uri "https://graphdatascience.ninja/$Jar" -OutFile "$Path.part"
  Move-Item "$Path.part" $Path
}
if ((Get-FileHash -Algorithm SHA256 $Path).Hash -ne $Sha256) {
  throw 'El plugin descargado no coincide con el esperado. Borralo y vuelve a ejecutar este script.'
}
Write-Host 'Listo. En clase, sin red: docker compose up -d'
