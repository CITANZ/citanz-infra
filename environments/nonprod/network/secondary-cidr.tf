# This association extends the existing VPC without replacing its subnet.
# The public/private subnet layout remains a separate, unapplied proposal.
resource "aws_vpc_ipv4_cidr_block_association" "secondary" {
  vpc_id     = aws_vpc.shared.id
  cidr_block = "10.20.1.0/24"

  lifecycle {
    prevent_destroy = true
  }
}
