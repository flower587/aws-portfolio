# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Elastic IP
resource "aws_eip" "main" {
  for_each = toset(["public-a", "public-b"])
  domain   = "vpc"
}

# NAT Gateway
resource "aws_nat_gateway" "main" {
  for_each = aws_eip.main

  allocation_id = each.value.id
  subnet_id     = aws_subnet.main[each.key].id
  depends_on    = [aws_internet_gateway.main]

  tags = {
    Name = "${var.project_name}-nat-${each.key}"
  }
}

# パブリックルートテーブル
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# EC2用ルートテーブル
resource "aws_route_table" "private_for_ec2" {
  vpc_id = aws_vpc.main.id

  for_each = aws_nat_gateway.main

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = each.value.id
  }

  tags = {
    Name = "${var.project_name}-private_for_ec2-rt-${each.key}"
  }
}

# RDS用テーブル
resource "aws_route_table" "private_for_RDS" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-private_for_RDS-rt"
  }
}

# サブネットとの関連付け
resource "aws_route_table_association" "public" {
  for_each = toset(["public-a", "public-b"])

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_for_ec2" {
  for_each = {
    "private-a" = "public-a"
    "private-c" = "public-b"
  }
  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.private_for_ec2[each.value].id
}

resource "aws_route_table_association" "private_for_RDS" {
  for_each = toset(["private-b", "private-d"])

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.private_for_RDS.id
}
