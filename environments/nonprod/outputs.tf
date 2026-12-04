output "vpc_id" {
  value = aws_vpc.shared.id
}

output "website_public_subnet_id" {
  value = aws_subnet.website_public_2a.id
}
