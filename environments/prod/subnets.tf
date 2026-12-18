# Reserve the remaining half of 10.200.1.0/24 for future subnets.
resource "aws_subnet" "public_2a" {
  vpc_id                  = aws_vpc.shared.id
  cidr_block              = "10.200.1.0/26"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = false

  tags = {
    Name        = "citanz-prod-shared-public-2a"
    Environment = "prod"
    Project     = "citanz"
  }
}

resource "aws_subnet" "private_2a" {
  vpc_id            = aws_vpc.shared.id
  cidr_block        = "10.200.1.64/26"
  availability_zone = "ap-southeast-2a"

  tags = {
    Name        = "citanz-prod-shared-private-2a"
    Environment = "prod"
    Project     = "citanz"
  }
}

resource "aws_internet_gateway" "shared" {
  vpc_id = aws_vpc.shared.id
  tags = {
    Name        = "citanz-prod-shared-igw"
    Environment = "prod"
    Project     = "citanz"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.shared.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shared.id
  }
  tags = {
    Name        = "citanz-prod-shared-public"
    Environment = "prod"
    Project     = "citanz"
  }
}

resource "aws_route_table_association" "public_2a" {
  subnet_id      = aws_subnet.public_2a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.shared.id
  tags = {
    Name        = "citanz-prod-shared-private"
    Environment = "prod"
    Project     = "citanz"
  }
}

resource "aws_route_table_association" "private_2a" {
  subnet_id      = aws_subnet.private_2a.id
  route_table_id = aws_route_table.private.id
}
