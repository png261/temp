resource "aws_vpc" "main" {
  cidr_block                       = var.vpc_cidr
  instance_tenancy                 = "default"
  enable_dns_support               = true
  enable_dns_hostnames             = true
  enable_network_address_usage_metrics = true
  tags                             = local.common_tags
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = local.common_tags
}

resource "aws_eip" "nat_gw" {
  count  = length(var.azs)
  domain = "vpc"
  tags   = merge(local.common_tags, { Name = format("%s-nat-gw-eip-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_nat_gateway" "main" {
  count         = length(var.azs)
  allocation_id = aws_eip.nat_gw[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags          = merge(local.common_tags, { Name = format("%s-nat-gw-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_subnet" "public" {
  count                   = length(var.public_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = element(var.public_cidrs, count.index)
  availability_zone       = element(var.azs, count.index)
  map_public_ip_on_launch = true
  tags                    = merge(local.common_tags, { Name = format("%s-public-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_subnet" "private" {
  count             = length(var.private_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.private_cidrs, count.index)
  availability_zone = element(var.azs, count.index)
  tags              = merge(local.common_tags, { Name = format("%s-private-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_route_table" "public" {
  count  = length(var.azs)
  vpc_id = aws_vpc.main.id
  tags   = merge(local.common_tags, { Name = format("%s-public-rt-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_route" "public_to_igw" {
  count                  = length(var.azs)
  route_table_id         = aws_route_table.public[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[count.index].id
}

resource "aws_route_table" "private" {
  count  = length(var.azs)
  vpc_id = aws_vpc.main.id
  tags   = merge(local.common_tags, { Name = format("%s-private-rt-%s", var.name, element(var.azs, count.index)) })
}

resource "aws_route" "private_to_nat_gw" {
  count                  = length(var.azs)
  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[count.index].id
}

resource "aws_route_table_association" "private" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_cloudwatch_log_group" "flow_log_group" {
  name              = format("/aws/vpc/flow-logs/%s", var.name)
  retention_in_days = 90
  tags              = local.common_tags
}

resource "aws_iam_role" "flow_log_role" {
  name               = format("%s-flow-log-role", var.name)
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "vpc-flow-logs.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
  tags = local.common_tags
}

resource "aws_iam_role_policy" "flow_log_policy" {
  name = format("%s-flow-log-policy", var.name)
  role = aws_iam_role.flow_log_role.id
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ],
      "Effect": "Allow",
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_vpc_flow_log" "main" {
  vpc_id              = aws_vpc.main.id
  iam_role_arn        = aws_iam_role.flow_log_role.arn
  log_destination_type = "cloud-watch-logs"
  log_destination     = aws_cloudwatch_log_group.flow_log_group.arn
  traffic_type        = "ALL"
}
