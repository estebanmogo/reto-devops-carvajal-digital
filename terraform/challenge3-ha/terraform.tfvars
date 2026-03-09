aws_region        = "us-east-1"
name_prefix       = "reto-devops"
vpc_state_path    = "../challenge2-vpc/terraform.tfstate"
container_image   = "estebanmogollon/reto-mapi-devops-public:latest"
container_port    = 3000
desired_count     = 3
task_cpu          = 256
task_memory       = 512
health_check_path = "/health"

tags = {
  Environment = "technical-test"
  Owner       = "estebanmogo"
}
