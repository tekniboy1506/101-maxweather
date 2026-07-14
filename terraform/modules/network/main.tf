data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "network"
    },
    var.tags
  )

  nat_subnet_keys = var.enable_nat_per_az ? keys(aws_subnet.public) : [keys(aws_subnet.public)[0]]

  # Split the VPC in half — one half feeds public subnets, the other feeds private
  # subnets — so the two tiers can use completely different masks (e.g. public /24,
  # private /20 for extra pod IPs) without any manual offset bookkeeping and with no
  # risk of the two ranges ever overlapping.
  public_block  = cidrsubnet(var.vpc_cidr_block, 1, 0)
  private_block = cidrsubnet(var.vpc_cidr_block, 1, 1)

  public_block_prefix_length  = tonumber(split("/", local.public_block)[1])
  private_block_prefix_length = tonumber(split("/", local.private_block)[1])

  # newbits to hand to cidrsubnet() for each tier: how many extra bits beyond that
  # tier's half get us to the mask the caller actually asked for.
  public_subnet_newbits  = var.public_subnet_mask - local.public_block_prefix_length
  private_subnet_newbits = var.private_subnet_mask - local.private_block_prefix_length
}

# ---------------------------------------------------------------------------
# VPC + Internet Gateway
# ---------------------------------------------------------------------------

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-vpc"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-igw"
  })
}

# ---------------------------------------------------------------------------
# Subnets — one public + one private per AZ
# ---------------------------------------------------------------------------

resource "aws_subnet" "public" {
  for_each = { for idx, az in local.azs : idx => az }

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.value
  cidr_block              = cidrsubnet(local.public_block, local.public_subnet_newbits, tonumber(each.key))
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name                                        = "${var.project_name}-${var.environment}-public-${each.value}"
    Tier                                        = "public"
    
    # Necessary tags for EKS cluster to connect with ALBs
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  })
}

resource "aws_subnet" "private" {
  for_each = { for idx, az in local.azs : idx => az }

  vpc_id            = aws_vpc.this.id
  availability_zone = each.value
  cidr_block        = cidrsubnet(local.private_block, local.private_subnet_newbits, tonumber(each.key))

  tags = merge(local.common_tags, {
    Name                                        = "${var.project_name}-${var.environment}-private-${each.value}"
    Tier                                        = "private"
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  })
}

# ---------------------------------------------------------------------------
# NAT Gateway(s) — one per AZ (HA) or a single shared one (cost-saving)
# ---------------------------------------------------------------------------

resource "aws_eip" "nat" {
  for_each = toset(local.nat_subnet_keys)
  domain   = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-nat-eip-${each.key}"
  })
}

resource "aws_nat_gateway" "this" {
  for_each      = aws_eip.nat
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id
  depends_on    = [aws_internet_gateway.this]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-nat-${each.key}"
  })
}

# ---------------------------------------------------------------------------
# Route tables
# ---------------------------------------------------------------------------

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-public-rt"
  })
}

resource "aws_route" "public" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id              = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# One private route table per AZ
resource "aws_route_table" "private" {
  for_each = aws_subnet.private
  vpc_id   = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-private-rt-${each.key}"
  })
}

resource "aws_route" "private_nat" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = var.enable_nat_per_az ? aws_nat_gateway.this[each.key].id : aws_nat_gateway.this[local.nat_subnet_keys[0]].id
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}