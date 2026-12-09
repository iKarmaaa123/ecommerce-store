service_names=(
  "api-gateway"
  "dashboard-api"
  "inventory-service"
  "notification-service"
  "order-service"
  "payment-service"
  "scheduler"
  "shipping-service"
  "worker"
)

registry="648767092427.dkr.ecr.us-east-1.amazonaws.com"

aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin "$registry"

for service in "${service_names[@]}"; do
  aws ecr create-repository --repository-name "$service"
  docker build -t "$service" -f "./services/$service/Dockerfile" "./services/$service"
  docker tag "$service:latest" "$registry/$service:latest"
  docker push "$registry/$service:latest"
done