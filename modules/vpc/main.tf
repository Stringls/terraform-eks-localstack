# modules/vpc/main.tf

data "aws_availability_zones" "available" {
  state = "available"
} 

locals {
  az_names = data.aws_availability_zones.available.names

  common_tags = {
    Project = var.project_name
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

resource "aws_internet_gateway" "main" {
  region = var.region

  vpc_id = aws_vpc.main.id

  tags = merge(
    { "Name" = var.name },
    local.common_tags,
  )

}

resource "aws_subnet" "public" {
  count = var.public_subnets
  region = var.region

  vpc_id = aws_vpc.main.id
  availability_zone = local.az_names[count.index]
  cidr_block = cidrsubnet(var.cidr, 8, count.index)
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(
    { 
      "Name" = "${var.name}-public-${count.index}",
      "kubernetes.io/role/elb" = "1"
    },
    local.common_tags,
    local.eks_tags
  )
}

resource "aws_subnet" "private" {
  count = var.private_subnets
  region = var.region

  vpc_id = aws_vpc.main.id
  availability_zone = local.az_names[count.index]
  cidr_block = cidrsubnet(var.cidr, 4, count.index + 1)

  tags = merge(
    { 
      "Name" = "${var.name}-private-${count.index}",
      "kubernetes.io/role/internal-elb" = "1"
    },
    local.common_tags,
    local.eks_tags
  )
}

resource "aws_eip" "nat" {
  count = var.public_subnets
  region = var.region

  domain = "vpc"
  
  tags = merge(
    { "Name" = "${var.name}-nat-eip-${count.index}" },
    local.common_tags
  )

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  count = var.public_subnets
  region = var.region
  
  allocation_id = aws_eip.nat[count.index].id
  subnet_id = aws_subnet.public[count.index].id

  tags = merge(
    { "Name" = "${var.name}-nat-gateway-${count.index}" },
    local.common_tags,
  )
}

resource "aws_route_table" "public" {
  region = var.region

  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id  = aws_internet_gateway.main.id
  }

  tags = merge(
    { "Name" = "${var.name}-public-route" },
    local.common_tags,
  )
}

resource "aws_route_table" "private" {
  count = var.private_subnets
  region = var.region

  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id  = aws_nat_gateway.main[count.index].id
  }

  tags = merge(
    { "Name" = "${var.name}-private-route-${count.index}" },
    local.common_tags,
  )
}

resource "aws_route_table_association" "public" {
  count = var.public_subnets
  region = var.region

  subnet_id = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = var.private_subnets
  region = var.region

  subnet_id = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

