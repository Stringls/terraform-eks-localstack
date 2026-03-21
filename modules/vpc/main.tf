# modules/vpc/main.tf

data "aws_availability_zones" "available" {
  state = "available"
} 

locals {
  az_names = data.aws_availability_zones.available.names

  common_tags = {
    Project = "Terraform EKS"
    Env = var.environment
    ManagedBy = "Terraform"
  }

  eks_tags = {
    "kubernetes.io/cluster/my-cluster" = "shared"
  }
}

################################################################################
# VPC
################################################################################


# 1. Основний ресурс VPC
resource "aws_vpc" "main" {
  region = var.region

  cidr_block = var.cidr

  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support = var.enable_dns_support

  tags = merge(
    { "Name" = var.name },
    local.common_tags,
    var.vpc_tags
  )
}

# 2. Internet Gateway (IGW) 
# Потрібен, щоб публічні підмережі мали вихід у світ
resource "aws_internet_gateway" "igw" {
  region = var.region

  vpc_id = aws_vpc.main.id

  tags = merge(
    { "Name" = var.name },
    local.common_tags,
    var.vpc_tags
  )

}

# 3. Публічні підмережі (Public Subnets)
# Тут зазвичай використовують count або for_each для нарізки по AZ (Availability Zones)
resource "aws_subnet" "public" {
  count = var.public_subnets

  region = var.region

  availability_zone = local.az_names[count.index]
  cidr_block = cidrsubnet(var.cidr, 8, count.index)
  map_public_ip_on_launch = var.map_public_ip_on_launch
  vpc_id = aws_vpc.main.id

  tags = merge(
    { "Name" = "${var.name}-public-${count.index}" },
    local.common_tags,
    var.public_subnet_tags
  )
}

# 4. Приватні підмережі (Private Subnets)
# Саме тут буде жити твій EKS та воркер-ноди
resource "aws_subnet" "private" {
  count = var.public_subnets

  region = var.region

  availability_zone = local.az_names[count.index]
  cidr_block = cidrsubnet(var.cidr, 4, count.index)
  vpc_id = aws_vpc.main.id

  tags = merge(
    { "Name" = "${var.name}-public-${count.index}" },
    local.common_tags,
    var.public_subnet_tags
  )
}

# 5. NAT Gateway (NGW)
# Дозволяє ресурсам у приватних підмережах (наприклад, подам у K8s) 
# ходити в інтернет за оновленнями, але не пускає нікого ззовні до них.
# Для економії в LocalStack можна створити один, у реальному Prod — по одному на AZ.
resource "aws_eip" "nat" {
  # Еластичний IP для кожного NAT Gateway
}

resource "aws_nat_gateway" "main" {
  # Прив'язка до aws_eip та публічної підмережі
}

# 6. Таблиці маршрутизації (Route Tables)
# Публічна: направляє трафік 0.0.0.0/0 через IGW
resource "aws_route_table" "public" {
  # Маршрут до IGW
}

# Приватна: направляє трафік 0.0.0.0/0 через NAT Gateway
resource "aws_route_table" "private" {
  # Маршрут до NAT Gateway
}

# 7. Асоціації таблиць маршрутизації (Route Table Associations)
# "Приклеюємо" підмережі до відповідних таблиць
resource "aws_route_table_association" "public" {
  # Зв'язок public subnets -> public route table
}

resource "aws_route_table_association" "private" {
  # Зв'язок private subnets -> private route table
}
