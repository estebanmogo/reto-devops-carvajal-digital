# Reto DevOps

Implementación completa de los tres desafíos del PDF:

1. App web que consume JokeAPI y RandomFox.
2. Infraestructura de red en AWS con Terraform.
3. Despliegue de la app en alta disponibilidad sobre ECS Fargate + ALB.

## Estado de entrega

- Desafío 1: completo
- Desafío 2: completo
- Desafío 3: completo
- Opcional Draw.io actualizado para desafío 3: completo
- Opcional manifiestos Kubernetes: completo

## Evidencias

- Imagen Docker pública: `estebanmogollon/reto-mapi-devops-public:latest`
- Despliegue local validado: `http://localhost:3002`
- Despliegue AWS validado: [http://reto-devops-alb-820286624.us-east-1.elb.amazonaws.com](http://reto-devops-alb-820286624.us-east-1.elb.amazonaws.com)
- Cuenta AWS usada para la prueba: `960828421721`
- Diagramas Draw.io y capturas: compartidos por separado en la nube/correo

## Estructura del repositorio

```text
.
├── public/                        # Frontend del dashboard
├── src/                           # Backend Express
├── scripts/                       # Scripts Bash para Docker
├── terraform/
│   ├── challenge2-vpc/            # VPC + subnets + NAT
│   └── challenge3-ha/             # ECS Fargate + ALB + seguridad
└── k8s/                           # Manifiestos Kubernetes opcionales
```

## Desafío 1: aplicación y contenedor

### Requisitos previos

- Node.js 20 o superior
- Docker
- Cuenta en Docker Hub

### Ejecutar la app localmente

```bash
npm install
npm start
```

La aplicación quedará disponible en [http://localhost:3000](http://localhost:3000).

### Construir y publicar la imagen en Docker Hub

El script espera credenciales por variables de entorno:

```bash
export DOCKERHUB_USERNAME="tu_usuario"
export DOCKERHUB_REPOSITORY="reto-mapi-devops-public"
export IMAGE_TAG="v1.0.0"
export DOCKERHUB_TOKEN="tu_token_opcional"

./scripts/build-and-push.sh
```

Notas:

- Si `DOCKERHUB_TOKEN` no está definido, el script usa la sesión actual de `docker login`.
- Para el desafío 3, el repositorio debe ser público para que ECS/Fargate pueda descargar la imagen sin autenticación interactiva.
- El script publica una imagen multi-arquitectura (`linux/amd64,linux/arm64`) para que el despliegue local funcione tanto en x86_64 como en Apple Silicon.
- El script genera la imagen, la etiqueta con `latest` y publica ambas etiquetas cuando aplica.

### Descargar y desplegar la imagen en local

```bash
export DOCKERHUB_USERNAME="tu_usuario"
export DOCKERHUB_REPOSITORY="reto-mapi-devops-public"
export IMAGE_TAG="v1.0.0"

./scripts/deploy-local.sh
```

El script:

- Descarga la imagen desde Docker Hub.
- Elimina el contenedor anterior si existe.
- Inicia el contenedor localmente.
- Verifica el endpoint `/health`.
- Muestra la URL final de acceso en navegador.

También puedes usar una referencia explícita:

```bash
IMAGE_NAME="tu_usuario/reto-mapi-devops-public:v1.0.0" ./scripts/deploy-local.sh
```

## Desafío 2: VPC con Terraform

Ubicación: `terraform/challenge2-vpc`

### Qué crea

- 1 VPC
- 3 subnets públicas
- 3 subnets privadas
- 1 Internet Gateway
- 3 NAT Gateways, uno por AZ
- Tablas de ruteo públicas y privadas

### Uso

```bash
cd terraform/challenge2-vpc
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

Diagrama Draw.io: compartido por separado.

## Desafío 3: alta disponibilidad sobre AWS

Ubicación: `terraform/challenge3-ha`

### Arquitectura implementada

- ECS Cluster con Fargate
- ECS Service con múltiples tareas en subnets privadas
- Application Load Balancer en subnets públicas
- Security Group público para el ALB
- Security Group privado para las tareas ECS
- CloudWatch Logs
- Consumo del estado remoto del desafío 2 mediante `terraform_remote_state`

### Uso

1. Despliega primero el challenge 2.
2. Copia y ajusta las variables del challenge 3:

```bash
cd terraform/challenge3-ha
cp terraform.tfvars.example terraform.tfvars
```

3. Ajusta `container_image` para apuntar a tu imagen pública en Docker Hub.
4. Verifica que `vpc_state_path` apunte al `terraform.tfstate` generado en el challenge 2.
5. Ejecuta:

```bash
terraform init
terraform plan
terraform apply
```

Salidas esperadas:

- `alb_dns_name`
- `application_url`

Diagrama Draw.io actualizado: compartido por separado.

## Opcional: despliegue en Kubernetes

Ubicación: `k8s`

Se incluyen manifests para:

- `Namespace`
- `ConfigMap`
- `Deployment` con 3 réplicas
- `Service` tipo `ClusterIP`
- `Ingress` para NGINX Ingress
- `kustomization.yaml`

La imagen usada en Kubernetes es:

- `estebanmogollon/reto-mapi-devops-public:latest`

### Despliegue con kubectl

```bash
kubectl apply -k k8s
```

### Acceso en entorno local

Si usas `minikube` o un clúster local con NGINX Ingress, agrega esta entrada a tu archivo de hosts:

```text
127.0.0.1 reto-devops.local
```

Luego podrás acceder con:

```bash
http://reto-devops.local
```

### Verificación

```bash
kubectl get pods -n reto-devops
kubectl get svc -n reto-devops
kubectl get ingress -n reto-devops
```

## Seguridad y decisiones técnicas

- La app no expone credenciales.
- El contenedor usa una imagen base liviana (`node:22-alpine`).
- Las tareas ECS viven en subnets privadas y no reciben IP pública.
- El acceso a la app se hace únicamente a través del ALB.
- El Security Group de ECS acepta tráfico solo desde el Security Group del ALB.
- Se usan archivos `*.tfvars` para la parametrización del despliegue.

## Credenciales y configuración

Variables sugeridas para Docker Hub:

```bash
export DOCKERHUB_USERNAME="tu_usuario"
export DOCKERHUB_REPOSITORY="reto-mapi-devops-public"
export IMAGE_TAG="latest"
export DOCKERHUB_TOKEN="token_opcional"
```

Variables principales para Terraform:

- `aws_region`
- `name_prefix`
- `vpc_cidr`
- `public_subnet_cidrs`
- `private_subnet_cidrs`
- `container_image`
- `desired_count`
- `vpc_state_path`

## Validación rápida

- `GET /health` responde el estado del servicio.
- `GET /api/joke` devuelve un chiste de programación.
- `GET /api/fox` devuelve la URL de una imagen aleatoria de zorro.
- `kubectl apply -k k8s` genera los recursos de Kubernetes del opcional.

## Entregables del PDF

- Código fuente de la aplicación: incluido en este repositorio.
- Script Bash para build/push de imagen Docker: `scripts/build-and-push.sh`
- Script Bash para despliegue local desde Docker Hub: `scripts/deploy-local.sh`
- Imagen Docker subida a Docker Hub: `estebanmogollon/reto-mapi-devops-public:latest`
- Código Terraform para VPC: `terraform/challenge2-vpc`
- Código Terraform para alta disponibilidad: `terraform/challenge3-ha`
- Archivos `tfvars`: incluidos en ambos desafíos Terraform.
- Diagramas Draw.io: compartidos por separado.
- Manifiestos Kubernetes opcionales: `k8s`
- README de uso y despliegue: este archivo.

## Limpieza

El entorno AWS quedó desplegado y genera costo mientras siga activo, en especial por los NAT Gateways, el ALB y las tareas Fargate.

Para eliminar todo:

```bash
cd terraform/challenge3-ha
terraform destroy

cd ../challenge2-vpc
terraform destroy
```
