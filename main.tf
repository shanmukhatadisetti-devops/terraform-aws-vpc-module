#VPC-SETUP
resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = local.common_name_suffix
  }
}
#IGW
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.common_name_suffix}-igw"
  }
}
#PUBLIC-SUBNET
resource "aws_subnet" "public" {
  count = length(var.public_cidr)
  vpc_id     = aws_vpc.main.id
  availability_zone = local.az_names[count.index]
  cidr_block =var.public_cidr[count.index]
  map_public_ip_on_launch = true
  
  tags = {
    Name = "${local.common_name_suffix}-public-${local.az_names[count.index]}"
  }
} 
#PRIVATE-SUBNET
resource "aws_subnet" "private" {
  count = length(var.private_cidr)
  vpc_id     = aws_vpc.main.id
  availability_zone = local.az_names[count.index]
  cidr_block =var.public_cidr[count.index]
  
  tags = {
    Name = "${local.common_name_suffix}-private-${local.az_names[count.index]}"
  }
}
#DATABASE-SUBNET
resource "aws_subnet" "database" {
  count = length(var.database_cidr)
  vpc_id     = aws_vpc.main.id
  availability_zone = local.az_names[count.index]
  cidr_block =var.public_cidr[count.index]
  
  tags = {
    Name = "${local.common_name_suffix}-database-${local.az_names[count.index]}"
  }
}  
#PUBLIC-ROUTE-TABLE
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.common_name_suffix}-public-route-table"
  }
}
#PRIVATE-ROUTE-TABLE
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.common_name_suffix}-private-route-table"
  }
}
#DATABASE-ROUTE-TABLE
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.common_name_suffix}-database-route-table"
  }
}

#EIP
resource "aws_eip" "main" {
  domain   = "vpc"
  tags = {
    Name = "${local.common_name_suffix}-eip"
  }
}

#NAT
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.main.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "${local.common_name_suffix}-nat"
  }
  depends_on = [aws_internet_gateway.main]
}

#PUBLIC-ROUTE
resource "aws_route" "public" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main.id
}

#PRIVATE-ROUTE
resource "aws_route" "private" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.main.id
}

#DATABASE-ROUTE
resource "aws_route" "database" {
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.main.id
}


#PUBLIC-ROUTE-TABLE-ASSOCIATION
resource "aws_route_table_association" "public" {
  count = length(var.public_cidr)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
#PRIVATE-ROUTE-TABLE-ASSOCIATION
resource "aws_route_table_association" "private" {
  count = length(var.private_cidr)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
#DATABASE-ROUTE-TABLE-ASSOCIATION
resource "aws_route_table_association" "database" {
  count = length(var.database_cidr)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}